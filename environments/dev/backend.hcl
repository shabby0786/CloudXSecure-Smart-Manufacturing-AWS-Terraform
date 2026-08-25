# Backend config for the DEV environment.
# Usage: terraform init -backend-config=environments/dev/backend.hcl
#
# The bucket/table below must already exist. Create them first with:
#   scripts/bootstrap.sh dev ap-south-1

bucket         = "cloudxsec-tfstate-dev"
key            = "cloudxsec/dev/terraform.tfstate"
region         = "ap-south-1"
dynamodb_table = "cloudxsec-tfstate-lock-dev"
encrypt        = true
