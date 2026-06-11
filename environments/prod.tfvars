project_name = "my-scheduler"
environment  = "prod"
aws_region   = "us-east-1"

# IAM
# lambda_role_permissions_boundary = "arn:aws:iam::123456789012:policy/permissions-boundary-policy"

# Secrets Manager
oracle_db_secret_arn   = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-scheduler/prod/oracle-credentials-xxxxxx"
postgres_db_secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-scheduler/prod/postgres-credentials-xxxxxx"

# Network
vpc_id     = "vpc-xxxxxxxxxxxxxxxxx"
subnet_ids = ["subnet-xxxxxxxxxxxxxxxxx", "subnet-yyyyyyyyyyyyyyyyy"]

# Lambda sizing
lambda_timeout     = 120
lambda_memory_size = 512
log_retention_days = 30

# Scheduler
scheduler_timezone = "America/Sao_Paulo"
scheduler_enabled  = true

# Lambda env vars
app_log_level  = "WARN"
db_host        = "prod-db.internal.example.com"
db_port        = "5432"
db_name        = "myapp_prod"
api_endpoint   = "https://api.example.com"
api_timeout_ms = "3000"
