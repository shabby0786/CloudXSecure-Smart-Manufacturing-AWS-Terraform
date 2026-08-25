# Security

## Security Philosophy

```
Identity -> IAM -> Network Security -> Encryption -> Application Security
-> Threat Detection -> Compliance -> Monitoring -> Backup/Recovery
```

Principles applied throughout: least privilege, encryption at rest and
in transit, private workloads with no unnecessary public exposure,
centralized logging, continuous security monitoring, policy
validation, auditable changes, and tested backup/recovery.

## Identity & Access Management

- **No SSH keys anywhere.** EC2 instances are reached only through
  AWS Systems Manager Session Manager (`modules/iam/ec2-role.tf`
  attaches `AmazonSSMManagedInstanceCore`). No security group in this
  project opens port 22.
- **One IAM role per service, scoped to exactly what it touches**
  (`modules/iam/*.tf`): the Lambda stream processor can read the
  Kinesis stream and write only to `processed/` in S3 and the metrics
  table; the EC2 role can read `processed/` and the RDS credential
  secret; Firehose can write only to `raw/`; the IoT rule can only
  `PutRecord` to the one Kinesis stream it's wired to.
- **RDS credentials are never touched by Terraform.**
  `manage_master_user_password = true` on the RDS instance
  (`modules/rds/instance.tf`) lets AWS generate, store, and rotate the
  master password directly in Secrets Manager. It never appears in
  `terraform.tfvars`, and only appears in Terraform state as a
  reference to the secret ARN, not the secret value itself.

## Network

- **Three-tier subnet layout**: public (NAT Gateway, ALB only),
  private app (EC2, Lambda ENIs), private db (RDS only, no route to
  the internet at all - not even through NAT, see
  `modules/vpc/routing.tf`).
- **Default-deny security groups**: the ALB accepts 80/443 from the
  internet; the app tier accepts 8080 from the ALB *only*; the
  database accepts 5432 from the app tier and Lambda *only*. No
  security group in this project has a `0.0.0.0/0` ingress rule
  except the ALB's public listener ports.
- **AWS WAF** in front of the ALB: AWS Managed Rule Groups
  (`AWSManagedRulesCommonRuleSet`, `AWSManagedRulesKnownBadInputsRuleSet`,
  `AWSManagedRulesSQLiRuleSet`) plus a 2,000-request/5-minute
  per-IP rate limit.
- **VPC Flow Logs** to CloudWatch Logs, covering all traffic
  (`ALL`), feeding GuardDuty and giving the SOC visibility into
  east-west traffic.

## Data Protection

- **Single customer-managed KMS key** (`modules/kms`) encrypts every
  data store: S3 (data lake + CloudTrail + Config buckets), DynamoDB,
  RDS storage, Kinesis, CloudWatch Logs, SNS, EBS volumes, and the AWS
  Backup vault. Most services reach the key through their own IAM
  role's permissions; CloudWatch Logs, SNS, CloudTrail, AWS Config,
  and AWS Backup call KMS as a service principal instead, so the key
  policy carries an explicit statement for each of those five - a
  commonly-missed step that otherwise fails encryption calls with
  AccessDenied while every IAM role looks correctly configured. The
  data lake's own **access-log bucket is the one exception** to "use
  the shared CMK everywhere": S3 server access logging cannot deliver
  to an SSE-KMS target, so that bucket specifically uses SSE-S3
  instead (see `modules/s3-data-lake/logging.tf`).
- **S3**: versioned, SSE-KMS, all four public-access-block settings
  enabled, lifecycle transitions raw telemetry to Glacier.
- **RDS**: storage encrypted, automated backups retained
  7-30 days depending on environment, Multi-AZ in prod.
- **DynamoDB**: point-in-time recovery enabled, TTL cleans up old
  metric items automatically.
- **EC2 root volumes**: encrypted with the shared KMS key, IMDSv2
  enforced (`http_tokens = "required"`), preventing the classic
  SSRF-to-instance-metadata attack path.

## Threat Detection

- **GuardDuty** (`modules/guardduty`): S3 protection and EBS malware
  scanning enabled; Kubernetes protection wired in but inactive (no
  EKS in this deployment - see `docs/architecture.md`).
- **Security Hub** (`modules/security-hub`): AWS Foundational Security
  Best Practices standard, aggregating GuardDuty/Config/Inspector
  findings into one place.
- **Inspector v2** (`modules/inspector`): continuous EC2 + ECR
  vulnerability scanning (no agent install needed - uses the SSM
  agent already present on the AMI).
- **All HIGH/CRITICAL findings** from all three route to the shared
  SNS topic via EventBridge rules, with an explicit SNS topic policy
  (`modules/sns/topic-policy.tf`) granting `events.amazonaws.com`
  publish rights - a step that's easy to miss and causes silent
  notification failures if skipped.

## Compliance

- **AWS Config** (`modules/config`): records all supported resource
  types account-wide, with 5 managed rules checking S3 public access,
  EBS/RDS encryption, IAM password policy, and CloudTrail status.
- **CloudTrail** (`modules/cloudtrail`): multi-region, log file
  validation enabled, delivered to both a dedicated encrypted S3
  bucket and CloudWatch Logs for real-time querying.
- **Policy-as-code** (`policies/`): reusable IAM policy documents,
  Checkov custom checks, and Terraform Sentinel/OPA-style policy
  snippets that CI can be extended to run beyond the baseline
  `.checkov.yaml` skip-list - see `policies/README.md`.

## Application Security

- ALB drops invalid headers (`drop_invalid_header_fields = true`).
- Target group health checks require an explicit `/health` 200
  response before an instance receives traffic.
- The placeholder application (`modules/compute/launch-template.tf`)
  runs as an unprivileged `nobody` user via systemd - replace this
  with your real application deployment, keeping the same
  least-privilege pattern.

## Known, Deliberate Trade-offs

- **ALB and RDS have `public_network_access`-adjacent settings left
  at their defaults rather than hardened to fully-private with
  Private Endpoints.** The ALB *must* be internet-facing to serve
  traffic; RDS is already unreachable from the internet by subnet
  design (no route at all) even though the resource-level setting
  isn't explicitly "private". See `docs/architecture.md` and the
  `.checkov.yaml` skip-list comments for the specific checks this
  affects and why.
- **HTTP (port 80) is allowed on the ALB when no ACM certificate is
  supplied** (`enable compute` without `acm_certificate_arn`), purely
  so the deployment is usable immediately. Supply a real certificate
  before handling any sensitive traffic - see `docs/deployment.md`.

## Recommendations for Further Hardening

- Add Private Endpoints for S3, DynamoDB, and Secrets Manager to
  remove the NAT Gateway dependency for AWS API traffic entirely.
- Issue a real ACM certificate + Route 53 record and set
  `acm_certificate_arn` to enforce HTTPS-only.
- Tighten the AWS Config rules from audit-only to `deny` via SCP/
  Config remediation actions once the team has reviewed initial
  compliance results.
- Add AWS Firewall Manager if this account ever becomes part of an
  AWS Organization with multiple accounts needing centrally-managed
  WAF/Security Hub/Config policy.
- Rotate the RDS master credential on a schedule beyond RDS's default
  behavior if your compliance framework requires a specific rotation
  cadence (Secrets Manager supports scheduled rotation Lambdas).
