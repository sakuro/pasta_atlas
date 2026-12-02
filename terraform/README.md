# Terraform — Pasta Atlas Infrastructure

## Structure

```
terraform/
  production/   # production infrastructure root
  local/        # S3 and SQS only — web app runs locally
```

### production

| File | Description |
|---|---|
| `main.tf` | HCP Terraform backend and providers |
| `variables.tf` | Production configuration inputs |
| `s3.tf` | mapshots bucket, CORS, the Compilatron avatar object |
| `assets.tf` | Assets bucket |
| `cloudfront.tf` | CloudFront distributions |
| `acm.tf` | ACM certificates (us-east-1) and their Cloudflare validation records |
| `dns.tf` | Cloudflare DNS records for the application and tiles domains |
| `network.tf` | Private subnets, fck-nat, S3 endpoint |
| `lambda.tf` | Lambda functions, Function URL, event source mapping |
| `lambda_support.tf` | Origin secret, artifacts bucket, log groups |
| `rds.tf` | RDS instance, subnet group, security groups |
| `bastion.tf` | Optional bastion instance (`create_bastion`) |
| `iam.tf` | Lambda execution role and policies |
| `ci_role.tf` | GitHub Actions OIDC role and its policies |
| `alarms.tf` | SNS topics and CloudWatch alarms (Lambda, SQS, RDS, NAT and CloudFront) |
| `dashboard.tf` | CloudWatch dashboard |
| `ssm.tf` | SSM parameters (secrets) |
| `scheduler.tf` | EventBridge Scheduler schedules for the stale upload, orphaned avatar and orphaned map cleanups, and their role |
| `sqs.tf` | SQS queue for S3 cleanup and its dead-letter queue |
| `outputs.tf` | Bucket, distribution, queue and RDS outputs |

## Credentials

The HCP Terraform organization and workspace are not written in `main.tf`. The project's `fnox.toml` supplies `TF_CLOUD_ORGANIZATION` and `PRODUCTION_TF_WORKSPACE`, and the `terraform:*` tasks pass the latter as `TF_WORKSPACE` for `production` only; `TF_WORKSPACE` in the environment would make the local backend of `local` switch to a new, empty workspace.

HCP Terraform authenticates with a team API token (organization tokens cannot lock or write state). Store it in 1Password as the `credential` field of the `HCP Terraform` item, which the project's `fnox.toml` refers to as `TF_TOKEN_app_terraform_io`; the `terraform:*` tasks run terraform through `fnox exec` for `production`, which exports it.

The Cloudflare provider reads its API token from `CLOUDFLARE_API_TOKEN`, also defined in the project's `fnox.toml`. The token is limited to the `pasta-atlas.app` and `layer8.works` zones (DNS Write and Zone Read).

## Before First Use

### 1. Initialize and apply

No `terraform.tfvars` is required. For `production`, `TF_VAR_admin_iam_user_names` in the project's `fnox.toml` names the administrators and has no default; see [Admin Interface](../doc/operations/admin.md#administrators). The other variables have defaults. `alarm_email` defaults to `null`; for `production`, `TF_VAR_alarm_email` in the project's `fnox.toml` sets it so that the dead-letter queue alarm is sent by email. Confirm the subscription.

```bash
mise run terraform:init production             # or local
mise run terraform:plan production             # or local
mise run terraform:apply production            # or local
```

Arguments after the environment are passed to `terraform plan` and `terraform apply`, for example `-var=create_bastion=true`.

`.env.development` points `AWS_PROFILE` and `AWS_ENDPOINT_URL` at Floci. For `production`, the `terraform:*` mise tasks set `AWS_PROFILE=terraform` and `TF_WORKSPACE` and unset `AWS_ENDPOINT_URL`; any other Terraform command against production must do the same, and any AWS CLI command must set `AWS_PROFILE` and unset `AWS_ENDPOINT_URL`.

### 2. Set secrets in SSM (production only)

After the first apply, set the actual values. Run each command with `AWS_PROFILE=terraform` and without `AWS_ENDPOINT_URL`, for example `env -u AWS_ENDPOINT_URL AWS_PROFILE=terraform aws ssm put-parameter ...`; otherwise it writes to Floci.

```bash
aws ssm put-parameter \
  --name /pasta-atlas/production/session_secret \
  --value "$(openssl rand -hex 64)" \
  --type SecureString \
  --overwrite

aws ssm put-parameter \
  --name /pasta-atlas/production/github_client_secret \
  --value "YOUR_GITHUB_CLIENT_SECRET" \
  --type SecureString \
  --overwrite

aws ssm put-parameter \
  --name /pasta-atlas/production/discord_client_secret \
  --value "YOUR_DISCORD_CLIENT_SECRET" \
  --type SecureString \
  --overwrite

aws ssm put-parameter \
  --name /pasta-atlas/production/steam_web_api_key \
  --value "YOUR_STEAM_WEB_API_KEY" \
  --type SecureString \
  --overwrite
```

`scripts/setup-app-db-user` creates the application's database user and stores `database_url`. It runs `psql` from this machine, but the RDS instance is private and its security group admits only the application's security group. Make the instance temporarily publicly accessible and allow your IP in the security group before running the script, and revert both afterwards; these changes are made outside Terraform. The script selects `AWS_PROFILE=terraform` and unsets `AWS_ENDPOINT_URL` itself. The RDS master password is managed by AWS Secrets Manager (`manage_master_user_password = true`). `origin_verify_secret` is generated by Terraform; do not set it by hand.

## Deploying a New Application Version

The `deploy.yml` workflow uploads the package to the artifacts bucket, syncs the assets to the assets bucket, updates the code of the four functions and invalidates `/assets/ftl-manifest.json` on the application distribution. See [Lambda](../doc/operations/lambda.md#deployment).

## Application Environment Variables

The Lambda functions receive env vars from `lambda.tf`; secrets are fetched from SSM at init. The table below lists the source for each variable.

### Production

| App env var | Source |
|---|---|
| `HANAMI_ENV` | `environment` variable |
| `SSM_PARAMETER_PREFIX` | `/pasta-atlas/production` |
| `APP_BASE_URL` | `https://` + `app_domain_name` |
| `S3_BUCKET` | mapshots bucket (`s3_bucket_name` output) |
| `CLOUDFRONT_BASE_URL` | `https://` + `maps_domain_name` |
| `PRESIGNED_URL_EXPIRY` | `presigned_url_expiry` variable (3600) |
| `STALE_UPLOAD_DAYS` | `stale_upload_days` variable (7) |
| `MAX_UPLOAD_IMAGE_BYTES` | `max_upload_image_bytes` variable (655360) |
| `MAX_UPLOAD_IMAGE_COUNT` | `max_upload_image_count` variable (10000) |
| `GITHUB_CLIENT_ID`, `DISCORD_CLIENT_ID` | `github_client_id`, `discord_client_id` variables |
| `HOME` | `/tmp` (the package directory is read-only) |
| `SQS_S3_CLEANUP_QUEUE_URL` | `sqs_s3_cleanup_queue_url` output |
| `SESSION_SECRET` | SSM: `/pasta-atlas/production/session_secret` |
| `GITHUB_CLIENT_SECRET` | SSM: `/pasta-atlas/production/github_client_secret` |
| `DISCORD_CLIENT_SECRET` | SSM: `/pasta-atlas/production/discord_client_secret` |
| `STEAM_WEB_API_KEY` | SSM: `/pasta-atlas/production/steam_web_api_key` |
| `DATABASE_URL` | SSM: `/pasta-atlas/production/database_url` |
| `ORIGIN_VERIFY_SECRET` | SSM: `/pasta-atlas/production/origin_verify_secret` (generated by Terraform) |

The `app` function also sets `AWS_LAMBDA_EXEC_WRAPPER`, `AWS_LWA_PORT` and `AWS_LWA_READINESS_CHECK_PATH` for the Lambda Web Adapter.

### Local (from `terraform output`)

| Output | App env var |
|---|---|
| `s3_bucket_name` | `S3_BUCKET` |
| `sqs_s3_cleanup_queue_url` | `SQS_S3_CLEANUP_QUEUE_URL` |

Database and session secret are managed locally in the local environment.
