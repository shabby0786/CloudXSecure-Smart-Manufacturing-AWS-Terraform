# Deployment Guide

## 1. Prerequisites

- Terraform >= 1.6 (`terraform version`)
- AWS CLI v2, configured with credentials (`aws sts get-caller-identity`)
- IAM permissions to create VPC, IAM, KMS, IoT, Kinesis, S3, DynamoDB,
  RDS, EC2/ALB/ASG, CloudWatch, CloudTrail, Config, GuardDuty, Security
  Hub, Inspector, Backup, Glue, Athena, and SNS resources (broad
  permissions - this is an account-level security platform)

## 2. Choose an Environment

| Environment | Purpose | NAT | RDS | Compute |
|---|---|---|---|---|
| `dev` | Development / testing | Single shared | db.t4g.micro, single-AZ | t3.micro x1 |
| `staging` | Pre-production validation | Single shared | db.t4g.small, single-AZ | t3.small x2 |
| `prod` | Production | One NAT per AZ (HA) | db.t4g.medium, Multi-AZ | t3.medium x3 |

## 3. Bootstrap the Remote State Backend (one-time, per environment)

```bash
./scripts/bootstrap.sh dev ap-south-1
# or: make bootstrap-dev
```

Creates the S3 bucket (`cloudxsec-tfstate-<env>`, versioned,
encrypted, public access blocked) and DynamoDB lock table
(`cloudxsec-tfstate-lock-<env>`) that `terraform init`'s S3 backend
needs. **Bucket names must be globally unique** - if taken, edit the
name in both `scripts/bootstrap.sh` and `environments/<env>/backend.hcl`.

## 4. Init, Plan, Apply

```bash
./scripts/deploy.sh dev
# or: make deploy-dev
```

Runs `terraform fmt -check`, `init`, `validate`, `plan`, prompts for
confirmation, then `apply`. Pass `-auto-approve` to skip the prompt.

Or directly:

```bash
terraform init -backend-config=environments/dev/backend.hcl
terraform validate
terraform plan  -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```

## 5. Retrieve the RDS Credential

RDS manages its own master password in Secrets Manager - Terraform
never touches it:

```bash
aws secretsmanager get-secret-value \
  --secret-id "$(terraform output -raw rds_master_user_secret_arn)" \
  --query SecretString --output text | jq .
```

## 6. Confirm the SNS Email Subscription

If you set `alert_email_addresses`, AWS sends a confirmation email to
each address after `apply` - click the link or no alerts (GuardDuty,
Security Hub, Inspector findings; Lambda/RDS/ALB alarms; Backup job
failures) will actually be delivered.

## 7. Send Test Telemetry

```bash
aws kinesis put-record \
  --stream-name "$(terraform output -raw kinesis_stream_name)" \
  --partition-key "press-line-3" \
  --data '{"machine_id":"press-line-3","metric_type":"TEMPERATURE","value":72.5,"unit":"celsius","timestamp":"2026-08-23T10:00:00Z"}' \
  --region ap-south-1
```

Within a few seconds:
- A new item in DynamoDB: `aws dynamodb scan --table-name $(terraform output -raw dynamodb_table_name)`
- A new object in S3 under `processed/`
- A `ReadingsByType` data point on the CloudWatch dashboard
- If `value >= TEMPERATURE_ALERT_THRESHOLD_CELSIUS` (default 90), an
  SNS alert

To connect a real device instead: attach `modules.iot.device_policy_name`
to its certificate, and have it publish to
`manufacturing/<its-thing-name>/telemetry`.

## 8. Query the Data Lake with Athena

After the nightly Glue crawler runs (or trigger it manually:
`aws glue start-crawler --name $(terraform output -raw glue_database_name | sed 's/_data_lake//')-processed-telemetry-crawler`),
query processed telemetry directly:

```sql
SELECT machine_id, metric_type, event_time
FROM "cloudxsec_dev_data_lake"."processed"
ORDER BY event_time DESC
LIMIT 100;
```

(Run this in the Athena console, workgroup =
`terraform output athena_workgroup_name` — or via
`aws athena start-query-execution`.)

## 9. View the Application

```bash
terraform output alb_dns_name
```

Open `http://<that-dns-name>/health` - should return `OK` (served by
the placeholder app in `modules/compute/launch-template.tf`; replace
with your real application deployment).

## 10. Testing

`tests/` holds two kinds of checks:
- **Static**: `scripts/validate.sh` (fmt/init/validate) and
  `scripts/security-scan.sh` (tflint/checkov) - run these before every
  PR, and CI re-runs them automatically.
- **Smoke test after apply**: `tests/smoke_test.sh` sends one Kinesis
  test record (step 7 above) and polls DynamoDB/S3 for the expected
  output, failing loudly if the pipeline isn't actually working
  end-to-end.

```bash
./tests/smoke_test.sh dev
```

## Tearing Down Completely

```bash
./scripts/destroy.sh dev
# or: make destroy-dev
```

Then, if you no longer need the environment at all:

```bash
aws s3 rb s3://cloudxsec-tfstate-dev --force
aws dynamodb delete-table --table-name cloudxsec-tfstate-lock-dev --region ap-south-1
```

## Troubleshooting

| Symptom | Likely Cause | Fix |
|---|---|---|
| `BucketAlreadyExists` during bootstrap | S3 bucket names are global | Pick a unique name in `backend.hcl` and `bootstrap.sh` |
| GuardDuty/Security Hub findings never arrive by email | SNS topic policy missing a principal | Check `modules/sns/topic-policy.tf` includes the service that should publish |
| `terraform apply` fails creating the RDS instance with a name/character error | `database_name` somehow got a hyphen | Confirm it's `local.name_prefix_underscored`, not `local.name_prefix`, in `database.tf` |
| ALB/target group creation fails with a name-length error | `project_name` set longer than the 14-char validation allows via `-var` override bypassing validation | Don't override past what `variables.tf`'s validation block allows |
| Athena query returns no rows | Glue crawler hasn't run yet | Trigger it manually (step 8) or wait for the nightly `cron(0 2 * * ? *)` schedule |
| Placeholder app not responding on `/health` | Instance still booting, or `enable_compute = false` | Wait ~2 minutes after `apply`; check ASG desired capacity |
