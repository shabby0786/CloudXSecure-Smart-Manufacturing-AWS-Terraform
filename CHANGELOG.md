# Changelog

All notable changes to this project are documented here. Format
loosely follows [Keep a Changelog](https://keepachangelog.com/).

## [1.0.0] - Initial Release

### Added
- Complete smart manufacturing platform across 20 reusable Terraform
  modules: vpc, security-groups, iam, kms, iot, kinesis, s3-data-lake,
  dynamodb, rds, compute, lambda, monitoring, cloudtrail, config,
  guardduty, security-hub, inspector, backup, glue-athena, sns.
- Three isolated environments (dev, staging, prod) with independent
  remote state, address spaces, and cost-tuned defaults.
- Real-time telemetry pipeline: IoT Core -> Kinesis -> Lambda
  (calculated metrics to DynamoDB) + Firehose (raw archive to S3).
- Analytics: Glue Data Catalog + crawler + Athena workgroup over the
  S3 data lake.
- Application tier: ALB + WAF (AWS managed rule groups) + Auto Scaling
  Group of EC2 instances, SSM Session Manager access only (no SSH
  keys, no port 22 anywhere).
- Full security/compliance stack: GuardDuty, Security Hub (AWS
  Foundational Security Best Practices), Inspector v2, AWS Config
  (5 managed rules), multi-region CloudTrail - all findings routed to
  a single SNS topic via EventBridge.
- AWS Backup covering RDS + DynamoDB on a daily schedule.
- Full documentation set: architecture, deployment, security,
  disaster-recovery.
- CI/CD: GitHub Actions (fmt/validate/TFLint, Checkov security scan,
  release automation), pre-commit hooks, a Makefile for common tasks.
- Cost controls: every expensive/optional service (RDS, compute, WAF,
  GuardDuty, Security Hub, Inspector, Config, Backup, Firehose,
  Analytics) is behind an `enable_*` variable, tuned smaller in dev
  and larger/HA in prod.

### Fixed (found during review, before first tag)
- **RDS database name**: PostgreSQL database names cannot contain
  hyphens (unlike the project's `name_prefix` naming convention
  everywhere else) - `database_name` is validated and passed as
  `local.name_prefix_underscored`.
- **Glue database name**: Hive-style catalog names also disallow
  hyphens - same underscored-name treatment.
- **ALB / target group names**: AWS caps these at 32 characters -
  explicitly truncated with `substr(...)` rather than trusting
  `name_prefix` to always be short enough (worst-case name_prefix
  verified at build time: 26/32 and 25/32 chars used).
- **EventBridge -> SNS delivery**: GuardDuty/Security Hub/Inspector
  finding routing via EventBridge rules requires an explicit SNS
  topic resource policy granting `events.amazonaws.com` (and
  `config.amazonaws.com`, `cloudwatch.amazonaws.com`,
  `backup.amazonaws.com`) publish rights - without it, rules create
  successfully but notifications silently never arrive.
- **AWS Backup selection ARN**: `modules/backup` requires the RDS
  instance **ARN**, not its identifier - added a dedicated
  `db_instance_arn` output to `modules/rds` rather than reusing the ID.
- **CloudWatch ALB alarms**: `AWS/ApplicationELB` metrics require the
  ALB's `arn_suffix` as the dimension value, not its full ARN - added
  as a dedicated output from `modules/compute`.
- Ran worst-case naming-constraint checks (longest allowed
  `project_name` + `staging`) against every AWS resource name in the
  project (ALB, S3 buckets, IAM roles, EventBridge rules, etc.) before
  tagging this release - see the build notes in this changelog entry
  for the specific limits checked.

## [1.0.1] - Review Fixes

### Fixed
- **KMS key policy was incomplete for services that call KMS as a
  service principal.** Only CloudWatch Logs and SNS had explicit
  key-policy statements; CloudTrail, AWS Config, and AWS Backup all
  write SSE-KMS-encrypted objects/vaults using their own service
  principal (not a role you control), and AWS's own documentation
  requires an explicit key-policy statement for each - without it,
  encryption calls fail with AccessDenied even though every IAM role
  looks correctly configured. Added statements for
  `cloudtrail.amazonaws.com`, `config.amazonaws.com`, and
  `backup.amazonaws.com` (the latter including `kms:CreateGrant` with
  the `kms:GrantIsForAWSResource` condition, which AWS Backup requires).
- **IoT rule role was missing a KMS permission.** A producer calling
  `kinesis:PutRecord` on an SSE-KMS-encrypted stream also needs
  `kms:GenerateDataKey` on that key - `modules/iam/iot-role.tf` only
  granted the Kinesis action, so every telemetry message from AWS IoT
  Core would have failed at runtime with a confusing KMS-origin
  AccessDenied error, not an IoT/Kinesis one.
- **S3 access logging was self-referential AND silently broken.** The
  data lake bucket logged to itself, but more importantly: S3 server
  access logging does not support delivery to a bucket with default
  SSE-KMS encryption, which the data lake bucket has. Logs would never
  have been delivered at all. Replaced with a dedicated
  `<name_prefix>-data-lake-logs-<suffix>` bucket using SSE-S3 (AES256)
  specifically, which is a hard requirement of the S3 Log Delivery
  group, not a downgrade in security posture for log-metadata objects.
- **Lambda archive output path depended on a `build/` subdirectory**
  that doesn't exist in a fresh clone. While the `archive` provider
  generally creates missing parent directories automatically, this
  removed the dependency entirely by writing the zip directly into
  `path.module` instead - simpler and zero-risk.
- **AWS provider version pinned** from the broad `~> 5.0` (spans
  dozens of minor releases) to `~> 5.70` (patch-level updates only) -
  every resource/attribute in this project was verified against that
  specific provider line.

### Changed
- `.gitignore` comment expanded to explicitly document why
  `environments/*/terraform.tfvars` is safe to track (no secrets - RDS
  credentials are AWS-managed) and where a future secret-bearing
  variable should go instead.
- This release's git history was reset to a single clean commit
  (rather than layering onto v1.0.0's history) so a fresh GitHub
  repository starts from one coherent, reviewable initial commit.

## [Unreleased]

### Planned
- ECS/EKS as alternative compute backends (this release ships EC2 +
  Auto Scaling Group + ALB only - see docs/architecture.md for the
  scope decision and extension notes).
- Private Endpoints for S3/DynamoDB/Secrets Manager (currently NAT
  Gateway-routed).
- Additional Security Hub/Config custom rules beyond the AWS managed
  baseline.
