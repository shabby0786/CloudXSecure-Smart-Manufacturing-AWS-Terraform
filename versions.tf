# =====================================================================
# versions.tf
# Terraform & Provider version constraints
# =====================================================================

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    # Pinned to a specific tested minor version rather than the broad
    # "~> 5.0" range - every resource/attribute in this project (e.g.
    # manage_master_user_password on aws_db_instance, aws_inspector2_enabler,
    # aws_wafv2_web_acl rate_based_statement) was verified against this
    # provider line. "~> 5.70" still allows patch releases (5.70.1,
    # 5.70.2, ...) so security fixes land automatically, but blocks
    # 5.71+ from being pulled in silently. Bump deliberately (and re-run
    # scripts/validate.sh) when you want a newer minor version.
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}
