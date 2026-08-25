# Backend config for the STAGING environment.
# Usage: terraform init -backend-config=environments/staging/backend.hcl
#
# The bucket/table below must already exist. Create them first with:
#   scripts/bootstrap.sh staging ap-south-1

bucket         = "cloudxsec-tfstate-staging"
key            = "cloudxsec/staging/terraform.tfstate"
region         = "ap-south-1"
dynamodb_table = "cloudxsec-tfstate-lock-staging"
encrypt        = true
