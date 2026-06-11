# ── Lambda execution role ──────────────────────────────────────────────────────

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "lambda_exec" {
  name                 = "${local.name_prefix}-lambda-exec"
  assume_role_policy   = data.aws_iam_policy_document.lambda_assume.json
  permissions_boundary = var.lambda_role_permissions_boundary
}

resource "aws_iam_role_policy_attachment" "lambda_vpc_execution" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# ── Secrets Manager read policy ───────────────────────────────────────────────

data "aws_iam_policy_document" "lambda_read_secrets" {
  statement {
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = local.secret_arns
  }
}

resource "aws_iam_policy" "lambda_read_secrets" {
  name        = "${local.name_prefix}-lambda-read-secrets"
  description = "Allows the ${local.name_prefix} Lambda to read secrets from Secrets Manager."
  policy      = data.aws_iam_policy_document.lambda_read_secrets.json
}

resource "aws_iam_role_policy_attachment" "lambda_read_secrets" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = aws_iam_policy.lambda_read_secrets.arn
}

# ── EventBridge Scheduler execution role ──────────────────────────────────────

data "aws_iam_policy_document" "scheduler_assume" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["scheduler.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]

    # Restrict the scheduler role to only this account to prevent confused-deputy attacks
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_iam_role" "scheduler_exec" {
  name               = "${local.name_prefix}-scheduler-exec"
  assume_role_policy = data.aws_iam_policy_document.scheduler_assume.json
}

data "aws_iam_policy_document" "scheduler_invoke_lambda" {
  statement {
    effect    = "Allow"
    actions   = ["lambda:InvokeFunction"]
    resources = [aws_lambda_function.this.arn]
  }
}

resource "aws_iam_policy" "scheduler_invoke_lambda" {
  name        = "${local.name_prefix}-scheduler-invoke-lambda"
  description = "Allows the EventBridge Scheduler to invoke the ${local.name_prefix} Lambda function."
  policy      = data.aws_iam_policy_document.scheduler_invoke_lambda.json
}

resource "aws_iam_role_policy_attachment" "scheduler_invoke_lambda" {
  role       = aws_iam_role.scheduler_exec.name
  policy_arn = aws_iam_policy.scheduler_invoke_lambda.arn
}
