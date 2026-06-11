# ── Infrastructure ────────────────────────────────────────────────────────────

variable "project_name" {
  description = "Name of the project, used as a prefix for all AWS resource names."
  type        = string
  nullable    = false
}

variable "environment" {
  description = "Deployment environment name. One of: dev, staging, prod."
  type        = string
  nullable    = false

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region where all resources will be deployed."
  type        = string
  nullable    = false
}

# ── Network ───────────────────────────────────────────────────────────────────

variable "vpc_id" {
  description = "ID of the VPC where the Lambda function will be deployed."
  type        = string
  nullable    = false
}

variable "subnet_ids" {
  description = "List of private subnet IDs where the Lambda function will run."
  type        = list(string)
  nullable    = false
}

# ── Lambda ─────────────────────────────────────────────────────────────────────

variable "lambda_timeout" {
  description = "Maximum execution time for the Lambda function, in seconds (1–900)."
  type        = number
  default     = 60
}

variable "lambda_memory_size" {
  description = "Amount of memory allocated to the Lambda function, in MB (128–10240)."
  type        = number
  default     = 128
}

variable "log_retention_days" {
  description = "Number of days CloudWatch log events are retained before expiring."
  type        = number
  default     = 14
}

# ── Scheduler ─────────────────────────────────────────────────────────────────

variable "scheduler_timezone" {
  description = "IANA timezone used to evaluate the schedule expression (e.g., America/Sao_Paulo)."
  type        = string
  default     = "UTC"
}

variable "scheduler_enabled" {
  description = "Whether the EventBridge Scheduler schedule is active."
  type        = bool
  default     = true
}

# ── IAM ───────────────────────────────────────────────────────────────────────

variable "lambda_role_permissions_boundary" {
  description = "ARN of the IAM managed policy to use as permissions boundary for the Lambda execution role. Set to null to omit."
  type        = string
  default     = null
}

# ── Secrets Manager ───────────────────────────────────────────────────────────

variable "oracle_db_secret_arn" {
  description = "ARN of the Secrets Manager secret containing Oracle DB credentials."
  type        = string
  nullable    = false
}

variable "postgres_db_secret_arn" {
  description = "ARN of the Secrets Manager secret containing PostgreSQL credentials."
  type        = string
  nullable    = false
}

# ── Lambda environment variables ───────────────────────────────────────────────

variable "app_log_level" {
  description = "Application log level passed to the Lambda function via environment variable."
  type        = string
  default     = "INFO"

  validation {
    condition     = contains(["DEBUG", "INFO", "WARN", "ERROR"], var.app_log_level)
    error_message = "Must be one of: DEBUG, INFO, WARN, ERROR."
  }
}

variable "db_host" {
  description = "Database hostname or endpoint the Lambda function connects to."
  type        = string
  nullable    = false
}

variable "db_port" {
  description = "Database port the Lambda function connects to."
  type        = string
  default     = "5432"
}

variable "db_name" {
  description = "Name of the database the Lambda function uses."
  type        = string
  nullable    = false
}

variable "api_endpoint" {
  description = "Base URL of the external API consumed by the Lambda function."
  type        = string
  nullable    = false
}

variable "api_timeout_ms" {
  description = "HTTP timeout in milliseconds for external API calls made by Lambda."
  type        = string
  default     = "5000"
}
