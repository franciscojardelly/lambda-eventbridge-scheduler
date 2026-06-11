resource "aws_security_group" "lambda" {
  name        = "${local.name_prefix}-lambda"
  description = "Outbound-only security group for the ${local.name_prefix} Lambda function."
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}
