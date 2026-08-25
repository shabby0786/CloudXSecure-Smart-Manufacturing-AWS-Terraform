# =====================================================================
# modules/iam/ec2-role.tf
# Instance role for application-tier EC2 instances. Uses AWS Systems
# Manager (SSM) Session Manager for shell access instead of SSH keys -
# no inbound port 22, no key pair to manage or leak.
# =====================================================================

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2_app" {
  name               = "${var.name_prefix}-ec2-app-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-ec2-app-role"
  })
}

resource "aws_iam_instance_profile" "ec2_app" {
  name = "${var.name_prefix}-ec2-app-profile"
  role = aws_iam_role.ec2_app.name
}

# SSM Session Manager access (no SSH key needed) + basic CloudWatch
# agent permissions.
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2_app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_agent" {
  role       = aws_iam_role.ec2_app.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

data "aws_iam_policy_document" "ec2_permissions" {
  statement {
    sid    = "ReadDataLakeProcessedPrefix"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:ListBucket",
    ]
    resources = [
      var.s3_data_lake_bucket_arn,
      "${var.s3_data_lake_bucket_arn}/processed/*",
    ]
  }

  statement {
    sid    = "ReadWriteMetrics"
    effect = "Allow"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:Query",
      "dynamodb:PutItem",
    ]
    resources = [
      var.dynamodb_table_arn,
      "${var.dynamodb_table_arn}/index/*",
    ]
  }

  statement {
    sid    = "UseKmsKey"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey",
    ]
    resources = [var.kms_key_arn]
  }

  # Only granted when RDS is enabled - reads the auto-managed master
  # credential Secrets Manager secret RDS itself creates
  # (manage_master_user_password = true), never a manually-embedded
  # password.
  dynamic "statement" {
    for_each = var.rds_master_user_secret_arn != "" ? [1] : []
    content {
      sid       = "ReadRdsCredential"
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue"]
      resources = [var.rds_master_user_secret_arn]
    }
  }
}

resource "aws_iam_policy" "ec2_permissions" {
  name   = "${var.name_prefix}-ec2-app-policy"
  policy = data.aws_iam_policy_document.ec2_permissions.json
}

resource "aws_iam_role_policy_attachment" "ec2_permissions" {
  role       = aws_iam_role.ec2_app.name
  policy_arn = aws_iam_policy.ec2_permissions.arn
}
