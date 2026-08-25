#!/usr/bin/env bash
# =====================================================================
# validate.sh
# Formats, initializes (without backend, for a quick syntax-only
# pass), and validates the Terraform configuration.
# =====================================================================

set -euo pipefail

echo ">> terraform fmt -check -recursive"
terraform fmt -check -recursive

echo ">> terraform init -backend=false"
terraform init -backend=false -input=false

echo ">> terraform validate"
terraform validate

echo "Validation passed."
