# =====================================================================
# locals.tf
# Naming convention, common tags, and shared data sources used across
# the whole configuration.
# =====================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # Naming convention: <project>-<environment>-<resource>
  name_prefix = "${var.project_name}-${var.environment}"

  # A hyphen-free variant, required for the handful of AWS resources
  # that don't allow hyphens in this position (RDS database name,
  # Glue database name).
  name_prefix_underscored = replace(local.name_prefix, "-", "_")

  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.name

  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Repository  = "CloudXSecure-Smart-Manufacturing-AWS-Terraform"
    },
    var.tags
  )
}
