# =====================================================================
# backend.tf
# Remote state backend: S3 (state storage) + DynamoDB (state locking).
#
# NOTE: Terraform does not allow variables inside a backend block.
# Backend values are supplied at `terraform init` time using a
# per-environment file, e.g.:
#
#   terraform init -backend-config=environments/dev/backend.hcl
#
# The S3 bucket + DynamoDB table referenced by the backend config MUST
# already exist before `terraform init`. Use scripts/bootstrap.sh to
# create them (chicken-and-egg problem: backend infra cannot be
# created by the same state it stores).
# =====================================================================

terraform {
  backend "s3" {
    # All values (bucket, key, region, dynamodb_table, encrypt) are
    # provided via -backend-config=environments/<env>/backend.hcl
  }
}
