# Admin Interface

The admin interface is a server-rendered part of the application (`slices/admin`) that runs in its own Lambda function. Nothing public leads to it: no CloudFront distribution, no domain and no shared secret. Administrators reach it through a proxy on their own machine that signs the requests with their AWS credentials.

```mermaid
flowchart LR
    Browser --> Proxy["127.0.0.1:7100<br/>mise run admin:proxy"]
    Proxy -->|"SigV4"| URL["admin Function URL<br/>AuthType AWS_IAM"]
    URL --> Fn["admin function<br/>Web Adapter + Puma"]
```

## Access control

- The Function URL requires IAM authentication, and its resource policy allows only the `pasta-atlas-production-admin` role to invoke it.
- Administrators are the IAM users named in `admin_iam_user_names`. They assume the role with MFA, and the trust policy requires the session name to be their IAM user name (`terraform/production/admin.tf`).
- The application takes the operator from `requestContext.authorizer.iam.userArn`, which the Lambda Web Adapter passes in the `x-amzn-request-context` header. For an assumed role it is the session ARN (`arn:aws:sts::<account>:assumed-role/<role>/<session name>`), so the last segment names the person.
- The slice trusts that header, which a viewer can set on the public Function URL. Hanami therefore loads no slice unless `HANAMI_SLICES` names it (`config/app.rb`); only the admin function sets `HANAMI_SLICES=admin`, and the `app` function leaves it unset.
- The admin function sets `FUNCTION_URL_AUTH_TYPE=AWS_IAM`, which turns `OriginVerify` off: there is no origin secret behind an IAM-authenticated URL.
- The admin responses carry their own headers (`slices/admin/config/slice.rb`): not cacheable, no framing, and a content security policy that allows no script and only a stylesheet of its own origin.

## Administrators

`admin_iam_user_names` has no default; set `TF_VAR_admin_iam_user_names` to an HCL list such as `["alice"]` (the project's `fnox.toml` does this for `production`). The users must already exist and have an MFA device; Terraform only names them in the trust policy. The fnox daemon caches resolved values, so run `fnox daemon clear` after changing the value and before applying.

## Using it

Add a profile to `~/.aws/config`:

```ini
[profile pasta-atlas-admin]
role_arn = <admin_role_arn output of terraform/production>
source_profile = <profile with the access key of your IAM user>
mfa_serial = <ARN of the MFA device of your IAM user>
role_session_name = <your IAM user name>
region = ap-northeast-1
```

`role_session_name` is required: without it the CLI invents a session name, and the trust policy refuses the role. A profile that gets the credentials of the role in another way, such as `credential_process` assuming the role with MFA, works as well, as long as the session name is the IAM user name. Then start the proxy with the Function URL of the admin function:

```bash
url=$(env -u AWS_ENDPOINT_URL AWS_PROFILE=terraform aws lambda get-function-url-config \
  --function-name pasta-atlas-production-admin --query FunctionUrl --output text)
mise run admin:proxy --url "$url"
```

`--profile` and `--port` default to `pasta-atlas-admin` and `7100`. The proxy first reads the credentials of the profile (a profile with `mfa_serial` asks for the MFA code there), then prints an address with a token; open it in the browser. The token changes at every start, so open the new address after a restart. The proxy renews the credentials shortly before they expire, and the browser shows 502 when that fails, for example because the source of the MFA code is not available. Stop the proxy with Ctrl-C.

The proxy signs for whoever reaches it, so it listens on `127.0.0.1` only. It accepts only requests whose `Host` names it, that carry the cookie exchanged for the token printed at startup, and, when they change something, that come from its own origin. It forwards a short list of request headers, so the browser cannot set the operator. The requirements and the reasons are in `lib/admin_proxy/gate.rb` and `forwarder.rb`.

## Adding a feature

- Actions, views and templates go under `slices/admin`. `Admin::Action` rejects a request without an operator; an action reads it with `operator(request)`.
- Record the `userArn` with every change an action makes.
- The execution role of the function (`aws_iam_role.admin_function`) has only VPC access and SSM read access. Add the permissions of a feature to it together with the feature.
- The slice has no access to the repositories and operations of the app container. See [Application Structure](../architecture/application.md#slices).

To try the slice locally, start the server with `HANAMI_SLICES=admin` and send the header the Function URL would add:

```bash
curl -H 'x-amzn-request-context: {"authorizer":{"iam":{"userArn":"arn:aws:iam::0:user/dev"}}}' http://localhost:2300/admin
```
