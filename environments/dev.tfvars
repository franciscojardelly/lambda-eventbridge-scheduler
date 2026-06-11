project_name = "my-scheduler"
environment  = "dev"
aws_region   = "us-east-1"

# IAM
# lambda_role_permissions_boundary = "arn:aws:iam::123456789012:policy/permissions-boundary-policy"

# Secrets Manager
oracle_db_secret_arn   = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-scheduler/dev/oracle-credentials-xxxxxx"
postgres_db_secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-scheduler/dev/postgres-credentials-xxxxxx"

# Network
vpc_id     = "vpc-0e2b61bb672474ae6"
subnet_ids = ["subnet-01fa808f817a020f1", "subnet-052d104802a6f6e59", "subnet-0f07b05d2603bba58"]

# Lambda sizing
lambda_timeout     = 60
lambda_memory_size = 128
log_retention_days = 7

# Scheduler
scheduler_timezone = "UTC"
scheduler_enabled  = true

# Lambda env vars
app_log_level  = "DEBUG"
db_host        = "dev-db.internal.example.com"
db_port        = "5432"
db_name        = "myapp_dev"
api_endpoint   = "https://dev-api.example.com"
api_timeout_ms = "5000"
