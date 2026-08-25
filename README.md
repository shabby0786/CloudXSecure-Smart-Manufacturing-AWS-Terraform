# CloudXSecure — Enterprise Smart Manufacturing Platform on AWS

Production-ready, modular Terraform project deploying a secure,
scalable, highly-available AWS platform for smart manufacturing:
industrial IoT ingestion, real-time stream processing, a data lake,
a web application tier, and a full security/compliance/DR stack — all
from Infrastructure as Code with DevSecOps built in from day one.

## Business Problem

Manufacturing companies receive continuous data from machines, PLCs,
sensors, IoT devices, edge gateways, and ERP/MES systems. Manual
infrastructure deployment causes configuration drift, security
misconfiguration, inconsistent environments, and poor auditability.
This project deploys the complete platform from code so every
environment is reproducible, reviewable, and auditable by
construction. See [docs/architecture.md](docs/architecture.md) for
the full scenario and diagrams.

## Repository Structure

```
CloudXSecure-Smart-Manufacturing-AWS-Terraform/
├── README.md, LICENSE, CHANGELOG.md, CONTRIBUTING.md, Makefile, VERSION
├── .gitignore
│
├── versions.tf, providers.tf, backend.tf
├── variables.tf, locals.tf, outputs.tf, main.tf (index)
├── networking.tf     -> Phase 1: VPC, subnets, security groups
├── identity.tf       -> Phase 2: IAM
├── security.tf       -> Phase 2/7: KMS, GuardDuty, Security Hub, Inspector
├── compliance.tf     -> Phase 6: CloudTrail, AWS Config
├── iot.tf             -> Phase 3: AWS IoT Core
├── streaming.tf         -> Phase 3: Kinesis, Firehose, stream-processor Lambda
├── storage.tf              -> Phase 3: S3 Data Lake
├── database.tf                -> Phase 4: DynamoDB, RDS
├── analytics.tf                  -> Phase 4: Glue, Athena
├── compute.tf                       -> Phase 5: ALB, WAF, Auto Scaling Group
├── monitoring.tf                       -> Phase 6: CloudWatch, SNS
├── backup.tf                              -> Phase 8: AWS Backup / DR
│
├── terraform.tfvars.example
├── lambda/stream_processor.py    (Python 3.12 Kinesis consumer)
│
├── modules/            (20 reusable modules - see docs/architecture.md)
├── environments/{dev,staging,prod}/   (backend.hcl + terraform.tfvars each)
│
├── .github/workflows/  (terraform.yml, security-scan.yml, release.yml)
├── .tflint.hcl, .checkov.yaml, .pre-commit-config.yaml
├── policies/{iam,checkov,terraform}/  (policy-as-code reference library)
├── scripts/            (bootstrap.sh, deploy.sh, destroy.sh, validate.sh, security-scan.sh)
├── docs/               (architecture, deployment, security, disaster-recovery)
└── tests/smoke_test.sh (post-apply end-to-end pipeline check)
```

> **Why one file per phase instead of a single `main.tf`?** Terraform
> merges every `.tf` file in a directory into one configuration - this
> split is purely for readability/review. See
> [CONTRIBUTING.md](CONTRIBUTING.md) for the convention behind it.

## AWS Services Deployed

| Category | Services |
|---|---|
| Networking | VPC, 3-tier subnets (public/app/db), NAT Gateway(s), VPC Flow Logs, Security Groups |
| IoT | AWS IoT Core (device policy, topic rule, logging) |
| Streaming | Kinesis Data Stream, Kinesis Firehose |
| Compute | Lambda (stream processor), EC2 + Auto Scaling Group + ALB |
| Storage | S3 Data Lake (raw/processed/analytics prefixes, lifecycle to Glacier) |
| Database | DynamoDB (real-time metrics), RDS PostgreSQL (MES/ERP data) |
| Analytics | AWS Glue Data Catalog + Crawler, Amazon Athena |
| Security | IAM (least privilege), KMS, AWS WAF, GuardDuty, Security Hub, Inspector v2 |
| Compliance | AWS Config (5 managed rules), CloudTrail (multi-region) |
| Monitoring | CloudWatch (log groups, alarms, dashboard), SNS |
| Backup / DR | AWS Backup (RDS + DynamoDB, daily, KMS-encrypted vault) |
| DevSecOps | GitHub Actions, TFLint, Checkov, pre-commit, release automation |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.6
- AWS CLI v2, configured with credentials (`aws sts get-caller-identity`)
- Broad IAM permissions (this is an account-level security platform:
  VPC, IAM, KMS, IoT, Kinesis, S3, DynamoDB, RDS, EC2/ALB/ASG,
  CloudWatch, CloudTrail, Config, GuardDuty, Security Hub, Inspector,
  Backup, Glue, Athena, SNS)

## Quick Start

```bash
git clone <this-repo-url>
cd CloudXSecure-Smart-Manufacturing-AWS-Terraform

# 1. One-time: create the remote state bucket + lock table
./scripts/bootstrap.sh dev ap-south-1        # or: make bootstrap-dev

# 2. Init, plan, apply (interactive confirmation before apply)
./scripts/deploy.sh dev                      # or: make deploy-dev

# 3. Verify the pipeline end-to-end
./tests/smoke_test.sh dev
```

Full step-by-step instructions, including sending real device
telemetry and querying the data lake with Athena, are in
[docs/deployment.md](docs/deployment.md).

## Environments

Three environments are pre-configured: `dev`, `staging`, `prod`. Each
has isolated remote state, its own address space, and cost-tuned
defaults (smaller instances and a single shared NAT Gateway in
dev/staging; Multi-AZ RDS and one NAT per AZ in prod). Every
expensive/optional service (`enable_rds`, `enable_compute`,
`enable_waf`, `enable_guardduty`, `enable_security_hub`,
`enable_inspector`, `enable_config`, `enable_backup`,
`enable_firehose`, `enable_analytics`) is an independent toggle — see
`environments/*/terraform.tfvars`.

## Terraform Commands Cheat Sheet

```bash
make fmt                # terraform fmt -recursive
make validate           # fmt-check + init(no backend) + validate
make security-scan      # tflint + checkov (requires local install)
make plan-dev            # terraform plan against dev
make deploy-dev             # fmt/init/validate/plan/apply (interactive)
make destroy-dev                # guarded destroy
```

Or run the underlying scripts/Terraform commands directly — see
[docs/deployment.md](docs/deployment.md).

## CI/CD & Local Tooling

- **`.github/workflows/terraform.yml`** — `terraform fmt -check`,
  `validate`, and TFLint on every push/PR.
- **`.github/workflows/security-scan.yml`** — Checkov, on every
  push/PR and weekly on a schedule (rule sets update independently of
  this repo).
- **`.github/workflows/release.yml`** — tags + publishes a GitHub
  Release whenever `VERSION` is bumped and merged, using the matching
  `CHANGELOG.md` section as release notes.
- **`.tflint.hcl`** / **`.checkov.yaml`** — linter/scanner configs,
  with a short, documented skip-list for this project's deliberate
  design choices (see `docs/security.md`).
- **`.pre-commit-config.yaml`** — the same checks as local git hooks:
  `pre-commit install`, then every commit auto-runs them.
- **`policies/`** — a policy-as-code reference library (example IAM
  policies, a custom Checkov check, Sentinel/OPA snippets) for
  extending the baseline as the platform matures.

## Documentation

- [Architecture](docs/architecture.md) — business scenario, diagrams, design decisions
- [Deployment Guide](docs/deployment.md) — full setup/teardown/testing walkthrough
- [Security](docs/security.md) — IAM, network, encryption, threat detection, compliance
- [Disaster Recovery](docs/disaster-recovery.md) — backup mechanisms, restore procedures, RTO/RPO

## License

MIT — see [LICENSE](LICENSE).
