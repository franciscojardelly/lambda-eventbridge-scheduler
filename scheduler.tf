resource "aws_scheduler_schedule" "every_10_min" {
  name        = "${local.name_prefix}-every-10min"
  description = "Invokes the ${local.name_prefix} Lambda function every 10 minutes."
  group_name  = "default"
  state       = var.scheduler_enabled ? "ENABLED" : "DISABLED"

  schedule_expression          = "rate(10 minutes)"
  schedule_expression_timezone = var.scheduler_timezone

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.this.arn
    role_arn = aws_iam_role.scheduler_exec.arn

    retry_policy {
      maximum_retry_attempts       = 2
      maximum_event_age_in_seconds = 300
    }
  }
}
