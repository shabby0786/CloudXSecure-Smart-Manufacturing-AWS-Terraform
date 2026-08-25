# Backend config for the PROD environment.
# Usage: terraform init -backend-config=environments/prod/backend.hcl
#
# The bucket/table below must already exist. Create them first with:
#   scripts/bootstrap.sh prod ap-south-1

bucket         = "cloudxsec-tfstate-prod"
key            = "cloudxsec/prod/terraform.tfstate"
region         = "ap-south-1"
dynamodb_table = "cloudxsec-tfstate-lock-prod"
encrypt        = true
