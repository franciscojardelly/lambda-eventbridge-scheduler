output "this_lambda_function_arn" {
  description = "ARN of the Lambda function."
  value       = aws_lambda_function.this.arn
}

output "this_lambda_function_name" {
  description = "Name of the Lambda function."
  value       = aws_lambda_function.this.function_name
}

output "lambda_exec_role_arn" {
  description = "ARN of the Lambda execution IAM role."
  value       = aws_iam_role.lambda_exec.arn
}

output "scheduler_exec_role_arn" {
  description = "ARN of the EventBridge Scheduler execution IAM role."
  value       = aws_iam_role.scheduler_exec.arn
}

output "every_10_min_schedule_arn" {
  description = "ARN of the EventBridge Scheduler schedule."
  value       = aws_scheduler_schedule.every_10_min.arn
}

output "lambda_log_group_name" {
  description = "Name of the CloudWatch log group for the Lambda function."
  value       = aws_cloudwatch_log_group.lambda.name
}

output "lambda_security_group_id" {
  description = "ID of the security group attached to the Lambda function."
  value       = aws_security_group.lambda.id
}

output "dependencies_layer_version_arn" {
  description = "ARN of the Lambda layer version containing Python dependencies."
  value       = aws_lambda_layer_version.dependencies.arn
}
