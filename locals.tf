locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Consolidates all individual secret ARNs for the IAM policy resource list.
  # Add new secret variables here whenever a new secret is introduced.
  secret_arns = [
    var.oracle_db_secret_arn,
    var.postgres_db_secret_arn,
  ]

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
