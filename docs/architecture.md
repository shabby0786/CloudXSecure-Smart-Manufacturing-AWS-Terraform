# Architecture

## Business Problem

Manufacturing companies receive continuous data from machines, PLCs,
industrial sensors, IoT devices, edge gateways, production systems,
and ERP/MES applications. That data has to be collected, processed,
stored, analyzed, secured, monitored, and made recoverable. Manual
infrastructure deployment introduces configuration drift, security
misconfiguration, inconsistent environments, deployment errors, poor
auditability, and difficulty scaling.

This project deploys the complete platform from Terraform code so
every environment is reproducible, reviewable, and auditable by
construction.

## High-Level Data Flow

```
Industrial Machines / PLCs / Sensors / Edge Gateways
       |
       v
AWS IoT Core (device policy + topic rule)
       |
       v
Kinesis Data Stream  ---------------------------+
       |                                        |
       v                                        v
Lambda (stream processor)               Kinesis Firehose (optional)
       |                                        |
       +----------------+----------------+      |
       v                v                v      v
  DynamoDB        S3 Data Lake      CloudWatch  S3 Data Lake
 (metrics)        (processed/)      (metrics)   (raw/)
                        |
                        v
              Glue Crawler -> Glue Data Catalog
                        |
                        v
                Athena Workgroup (SQL analytics)
```

## Application Tier

```
Internet
   |
   v
AWS WAF (managed rule groups: Common, KnownBadInputs, SQLi, rate limit)
   |
   v
Application Load Balancer (public subnets)
   |
   v
Auto Scaling Group of EC2 instances (private app subnets, SSM access only)
   |
   v
RDS PostgreSQL (private db subnets, Multi-AZ optional)
```

## Security & Operations

```
All AWS API activity -----> CloudTrail (multi-region, S3 + CloudWatch Logs)
All resource config  -----> AWS Config (5 managed rules, continuous recording)
Threat intelligence  -----> GuardDuty (S3 protection, malware scan on EBS)
Finding aggregation  -----> Security Hub (AWS Foundational Security Best Practices)
Vulnerability scans  -----> Inspector v2 (EC2 + ECR)
                                  |
                                  v (via EventBridge)
                          SNS "alerts" topic
                                  |
                                  v
                          Email subscribers
```

## Infrastructure / DevSecOps

```
Developer -> GitHub -> Pull Request
                          |
                          v
              GitHub Actions (terraform.yml)
                terraform fmt -check
                terraform validate
                TFLint (root + every module)
                          |
              GitHub Actions (security-scan.yml)
                Checkov
                          |
                          v
                    Human review + approval
                          |
                          v
              terraform plan (local or CI, real credentials)
                          |
                          v
              terraform apply -> AWS
```

## What Terraform Builds (by Phase)

| Phase | Root file(s) | Modules |
|---|---|---|
| 1 | `networking.tf` | `vpc`, `security-groups` |
| 2 | `identity.tf`, `security.tf` | `iam`, `kms`, `guardduty`, `security-hub`, `inspector` |
| 3 | `iot.tf`, `streaming.tf`, `storage.tf` | `iot`, `kinesis`, `lambda`, `s3-data-lake` |
| 4 | `database.tf`, `analytics.tf` | `dynamodb`, `rds`, `glue-athena` |
| 5 | `compute.tf` | `compute` (ALB + WAF + ASG) |
| 6 | `monitoring.tf`, `compliance.tf` | `monitoring`, `sns`, `cloudtrail`, `config` |
| 8 | `backup.tf` | `backup` |
| 9 | `.github/workflows/` | (CI/CD, not Terraform) |

Phases 7 (validation), 10 (documentation), and the remaining apply/plan
steps from the original spec are process steps rather than
Terraform-managed resources - see `docs/deployment.md`.

## Repository Structure

```
CloudXSecure-Smart-Manufacturing-AWS-Terraform/
├── README.md, LICENSE, CHANGELOG.md, CONTRIBUTING.md, Makefile, VERSION
├── versions.tf, providers.tf, backend.tf
├── variables.tf, locals.tf, outputs.tf, main.tf (index)
├── networking.tf, identity.tf, security.tf, compliance.tf,
│   iot.tf, streaming.tf, storage.tf, database.tf, analytics.tf,
│   compute.tf, monitoring.tf, backup.tf
├── terraform.tfvars.example
├── lambda/stream_processor.py
├── modules/            (20 modules, see table above)
├── environments/{dev,staging,prod}/  (backend.hcl + terraform.tfvars)
├── .github/workflows/  (terraform.yml, security-scan.yml, release.yml)
├── .tflint.hcl, .checkov.yaml, .pre-commit-config.yaml
├── policies/{iam,checkov,terraform}/  (see docs/security.md)
├── scripts/            (bootstrap.sh, deploy.sh, destroy.sh, validate.sh, security-scan.sh)
├── docs/               (this file, deployment.md, security.md, disaster-recovery.md)
└── tests/              (see docs/deployment.md "Testing" section)
```

## Design Decisions

- **Compute = EC2 + Auto Scaling Group + ALB, not ECS/EKS.**
  Implementing production-grade ECS *and* EKS alongside EC2 would
  roughly triple the compute layer's scope (task definitions/services
  vs. node groups/IRSA/cluster autoscaler, each with their own
  security group and IAM patterns) without a corresponding increase
  in what the platform demonstrates architecturally. EC2 + ASG + ALB
  is a complete, production-viable pattern on its own (SSM-only
  access, encrypted EBS, IMDSv2 enforced, WAF-protected). GuardDuty's
  Kubernetes protection data source is already wired in (currently a
  no-op) so adding an EKS module later doesn't require touching the
  security stack.
- **No SSH keys anywhere.** Every EC2 instance is reachable only via
  AWS Systems Manager Session Manager. There is no port 22 open in
  any security group, no key pair to generate, distribute, rotate, or
  leak.
- **RDS credentials are never touched by Terraform.**
  `manage_master_user_password = true` lets RDS generate and rotate
  its own master password directly in Secrets Manager - Terraform
  never sees, sets, or stores it, closing off an entire class of
  "secret ended up in state/logs/tfvars" mistakes.
- **Every optional/expensive service is a toggle.** `enable_rds`,
  `enable_compute`, `enable_waf`, `enable_guardduty`,
  `enable_security_hub`, `enable_inspector`, `enable_config`,
  `enable_backup`, `enable_firehose`, `enable_analytics` all default
  differently per environment (see `environments/*/terraform.tfvars`)
  so a lean dev environment and a fully-hardened prod environment
  come from the *same* module code, not a forked copy.
- **Single shared KMS key, single shared SNS topic.** Simplifies key
  policy management and gives the SOC one place to route every
  alert/finding, appropriate for a platform this size. Split further
  per-workload if/when the account grows multiple independent teams.
- **Findings routing is explicit, not assumed.** GuardDuty, Security
  Hub, and Inspector findings reach the SNS topic via EventBridge
  rules *and* a corresponding SNS topic policy statement
  (`modules/sns/topic-policy.tf`) - a commonly-missed step that causes
  rules to "work" (no Terraform error) while notifications silently
  never arrive.
