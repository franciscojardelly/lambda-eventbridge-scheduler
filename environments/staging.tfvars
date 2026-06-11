project_name = "my-scheduler"
environment  = "staging"
aws_region   = "us-east-1"

# IAM
# lambda_role_permissions_boundary = "arn:aws:iam::123456789012:policy/permissions-boundary-policy"

# Secrets Manager
oracle_db_secret_arn   = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-scheduler/staging/oracle-credentials-xxxxxx"
postgres_db_secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-scheduler/staging/postgres-credentials-xxxxxx"

# Network
vpc_id     = "vpc-xxxxxxxxxxxxxxxxx"
subnet_ids = ["subnet-xxxxxxxxxxxxxxxxx", "subnet-yyyyyyyyyyyyyyyyy"]

# Lambda sizing
lambda_timeout     = 60
lambda_memory_size = 256
log_retention_days = 14

# Scheduler
scheduler_timezone = "UTC"
scheduler_enabled  = true

# Lambda env vars
app_log_level  = "INFO"
db_host        = "staging-db.internal.example.com"
db_port        = "5432"
db_name        = "myapp_staging"
api_endpoint   = "https://staging-api.example.com"
api_timeout_ms = "5000"
