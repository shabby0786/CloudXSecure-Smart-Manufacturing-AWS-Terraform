# =====================================================================
# Makefile
# Convenience wrappers around the scripts/ directory. `make help` for
# a summary. All targets are safe to run from a clean checkout.
# =====================================================================

.PHONY: help fmt validate security-scan bootstrap-dev bootstrap-staging bootstrap-prod \
        plan-dev plan-staging plan-prod deploy-dev deploy-staging deploy-prod \
        destroy-dev destroy-staging destroy-prod clean

help:
	@echo "CloudXSecure - Smart Manufacturing Platform"
	@echo ""
	@echo "  make fmt                 - terraform fmt -recursive"
	@echo "  make validate            - fmt-check + init(no backend) + validate"
	@echo "  make security-scan       - tflint + checkov (requires local install)"
	@echo "  make bootstrap-ENV       - create remote state backend for ENV (dev/staging/prod)"
	@echo "  make plan-ENV            - terraform plan against ENV"
	@echo "  make deploy-ENV          - fmt/init/validate/plan/apply against ENV (interactive)"
	@echo "  make destroy-ENV         - guarded destroy against ENV"
	@echo "  make clean               - remove local .terraform/ and *.tfplan files"

fmt:
	terraform fmt -recursive

validate:
	./scripts/validate.sh

security-scan:
	./scripts/security-scan.sh

bootstrap-dev:
	./scripts/bootstrap.sh dev ap-south-1

bootstrap-staging:
	./scripts/bootstrap.sh staging ap-south-1

bootstrap-prod:
	./scripts/bootstrap.sh prod ap-south-1

plan-dev:
	terraform init -reconfigure -backend-config=environments/dev/backend.hcl
	terraform plan -var-file=environments/dev/terraform.tfvars

plan-staging:
	terraform init -reconfigure -backend-config=environments/staging/backend.hcl
	terraform plan -var-file=environments/staging/terraform.tfvars

plan-prod:
	terraform init -reconfigure -backend-config=environments/prod/backend.hcl
	terraform plan -var-file=environments/prod/terraform.tfvars

deploy-dev:
	./scripts/deploy.sh dev

deploy-staging:
	./scripts/deploy.sh staging

deploy-prod:
	./scripts/deploy.sh prod

destroy-dev:
	./scripts/destroy.sh dev

destroy-staging:
	./scripts/destroy.sh staging

destroy-prod:
	./scripts/destroy.sh prod

clean:
	rm -rf .terraform *.tfplan modules/*/build
