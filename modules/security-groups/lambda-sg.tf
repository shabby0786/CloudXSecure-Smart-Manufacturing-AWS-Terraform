# =====================================================================
# modules/security-groups/lambda-sg.tf
# Stream-processor Lambda (runs in the app subnets): egress-only.
# =====================================================================

resource "aws_security_group" "lambda" {
  name        = "${var.name_prefix}-lambda-sg"
  description = "Security group for the Kinesis stream-processor Lambda"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound (AWS API calls via NAT/endpoints, RDS access)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-lambda-sg"
  })
}
