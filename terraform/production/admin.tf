# The admin interface: a function of its own behind a Function URL that requires IAM
# authentication, reached through a local signing proxy (`mise run admin:proxy`). No CloudFront
# distribution or shared secret stands in front of it.

data "aws_iam_user" "admin" {
  for_each = toset(var.admin_iam_user_names)

  user_name = each.value
}

# The role the administrators assume. Naming the users in the trust policy is enough within one
# account; they need no permission of their own beyond signing in.
resource "aws_iam_role" "admin" {
  name = "${var.app_name}-${var.environment}-admin"

  assume_role_policy   = data.aws_iam_policy_document.admin_assume_role.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "admin_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = [for user in data.aws_iam_user.admin : user.arn]
    }

    condition {
      test     = "Bool"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["true"]
    }

    # The session name ends up in the userArn the application records, so it must name the
    # person: without this condition the caller chooses it.
    condition {
      test     = "StringEquals"
      variable = "sts:RoleSessionName"
      values   = ["$${aws:username}"]
    }
  }
}

# The execution role is separate from the one of the public functions, so that it holds only
# what the admin operations need. Add permissions here together with the operation that needs them.
resource "aws_iam_role" "admin_function" {
  name = "${var.app_name}-${var.environment}-admin-function"

  assume_role_policy = data.aws_iam_policy_document.app_assume_role.json
}

resource "aws_iam_role_policy_attachment" "admin_function_lambda_vpc" {
  role       = aws_iam_role.admin_function.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

resource "aws_iam_role_policy_attachment" "admin_function_ssm" {
  role       = aws_iam_role.admin_function.name
  policy_arn = aws_iam_policy.app_ssm.arn
}

resource "aws_lambda_function" "admin" {
  function_name = local.lambda_function_names["admin"]
  role          = aws_iam_role.admin_function.arn
  runtime       = var.lambda_runtime
  architectures = ["arm64"]
  handler       = "run.sh"
  memory_size   = var.admin_memory_size
  timeout       = 30
  layers        = [var.web_adapter_layer_arn]

  filename         = data.archive_file.placeholder.output_path
  source_code_hash = data.archive_file.placeholder.output_base64sha256

  reserved_concurrent_executions = var.admin_reserved_concurrency

  vpc_config {
    subnet_ids         = local.lambda_vpc.subnet_ids
    security_group_ids = local.lambda_vpc.security_group_ids
  }

  environment {
    variables = merge(local.lambda_environment, {
      AWS_LAMBDA_EXEC_WRAPPER      = "/opt/bootstrap"
      AWS_LWA_PORT                 = "7000"
      AWS_LWA_READINESS_CHECK_PATH = "/up"
      # The admin slice is loaded only where it is named. The other functions leave this unset,
      # which loads no slice: the slice trusts a request header that a viewer can forge on the
      # public Function URL.
      HANAMI_SLICES = "admin"
      # There is no origin secret to check behind an IAM-authenticated URL.
      FUNCTION_URL_AUTH_TYPE = "AWS_IAM"
    })
  }

  depends_on = [aws_cloudwatch_log_group.lambda, aws_iam_role_policy_attachment.admin_function_lambda_vpc]

  lifecycle {
    ignore_changes = [filename, source_code_hash, tags["GitSha"]]
  }
}

resource "aws_lambda_function_url" "admin" {
  function_name      = aws_lambda_function.admin.function_name
  authorization_type = "AWS_IAM"
}

resource "aws_lambda_permission" "admin_url" {
  statement_id           = "FunctionURLAllowAdminRole"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.admin.function_name
  principal              = aws_iam_role.admin.arn
  function_url_auth_type = "AWS_IAM"
}

# Function URLs created after October 2025 also need lambda:InvokeFunction.
resource "aws_lambda_permission" "admin_url_invoke" {
  statement_id             = "FunctionURLAllowAdminRoleInvoke"
  action                   = "lambda:InvokeFunction"
  function_name            = aws_lambda_function.admin.function_name
  principal                = aws_iam_role.admin.arn
  invoked_via_function_url = true
}

# Deleting a user queues the S3 prefixes of their maps and avatar; the existing s3-cleanup function
# removes the objects, so the admin function needs no S3 permission.
data "aws_iam_policy_document" "admin_function_sqs" {
  statement {
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.s3_cleanup.arn]
  }
}

resource "aws_iam_role_policy" "admin_function_sqs" {
  name   = "s3-cleanup-queue"
  role   = aws_iam_role.admin_function.id
  policy = data.aws_iam_policy_document.admin_function_sqs.json
}
