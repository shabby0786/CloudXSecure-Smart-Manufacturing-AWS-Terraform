# Disaster Recovery

## What's Backed Up

| Data | Mechanism | Retention (dev / staging / prod) |
|---|---|---|
| RDS (relational MES/ERP data) | AWS Backup daily snapshot (`modules/backup`) + RDS automated backups | 14 / 30 / 90 days |
| DynamoDB (machine metrics) | AWS Backup daily snapshot + native point-in-time recovery (continuous, up to 35 days) | 14 / 30 / 90 days |
| S3 data lake | Versioning + Glacier lifecycle (raw/ prefix) | Indefinite by default (`s3_expiration_days = 0`) |
| CloudTrail logs | S3 versioning + Glacier after 365 days | Indefinite |
| Terraform state | S3 versioning on the backend bucket | Indefinite (every historical state version recoverable) |

AWS Backup runs on `backup_schedule_cron` (`cron(0 18 * * ? *)` -
18:00 UTC daily by default) via `modules/backup/plan.tf`, writing into
a single KMS-encrypted vault. Job failures (`BACKUP_JOB_FAILED`,
`RESTORE_JOB_FAILED`, `COPY_JOB_FAILED`) notify the SNS topic
immediately (`modules/backup/vault.tf`).

## Recovery Procedures

### Restore RDS from an AWS Backup recovery point

```bash
# 1. List recovery points in the vault
aws backup list-recovery-points-by-backup-vault \
  --backup-vault-name "$(terraform output -raw backup_vault_name)"

# 2. Start a restore job (creates a NEW RDS instance - does not
#    overwrite the existing one)
aws backup start-restore-job \
  --recovery-point-arn <arn-from-step-1> \
  --iam-role-arn <backup-role-arn> \
  --metadata file://restore-metadata.json
```

Cut the application over to the restored instance's new endpoint once
validated, then update `rds_master_username`/reconnect strings and
re-`apply` if you want Terraform to adopt the restored instance going
forward (or decommission the old one and re-point DNS/config instead).

### Restore RDS from native automated backups (point-in-time)

```bash
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier "$(terraform output -raw rds_endpoint | cut -d: -f1)" \
  --target-db-instance-identifier cloudxsec-dev-db-restored \
  --restore-time 2026-08-23T09:00:00Z
```

Faster than a full AWS Backup restore for recent point-in-time needs;
AWS Backup is the better choice for longer-retention or
cross-mechanism recovery.

### Restore DynamoDB

Two independent options:
- **Point-in-time recovery** (near-instant, up to 35 days back):
  `aws dynamodb restore-table-to-point-in-time`
- **AWS Backup recovery point** (matches the same daily schedule as
  RDS): `aws backup start-restore-job` with the DynamoDB recovery
  point ARN.

### Recover a deleted/corrupted S3 object

Versioning is enabled on every bucket this project creates - list and
restore a prior version directly:

```bash
aws s3api list-object-versions --bucket "$(terraform output -raw s3_data_lake_bucket_name)" --prefix processed/
aws s3api get-object --bucket <bucket> --key <key> --version-id <version-id> restored-object
```

### Recover Terraform state itself

```bash
aws s3api list-object-versions --bucket cloudxsec-tfstate-dev --prefix cloudxsec/dev/terraform.tfstate
aws s3api get-object --bucket cloudxsec-tfstate-dev --key cloudxsec/dev/terraform.tfstate --version-id <version-id> recovered.tfstate
```

## Regional Disaster Recovery Strategy

This project deploys to a **single AWS region** per environment by
design (kept simple and cost-controlled for the initial rollout - see
`docs/architecture.md`'s scope decisions). For a full cross-region DR
strategy, extend it with:

1. **S3 Cross-Region Replication** on the data lake bucket to a
   second region.
2. **RDS cross-region read replica** (`aws_db_instance` with
   `replicate_source_db` pointed at another region's provider alias),
   promotable to primary on failover.
3. **DynamoDB Global Tables** instead of a single-region table, for
   active-active multi-region reads/writes.
4. **A second `environments/dr/` directory** with its own backend and
   `aws_region`, deployed from the same module code - the whole point
   of this repo's module structure is that this is a config change,
   not a rewrite.
5. **Route 53 health checks + failover routing policy** in front of
   the ALBs in each region.

None of the above is provisioned by this initial release (tracked in
`CHANGELOG.md`'s Unreleased section) - single-region + AWS Backup +
S3/RDS/DynamoDB point-in-time recovery covers the "accidental
deletion / corruption / single-AZ failure" DR scenarios that matter
most for an initial rollout; add cross-region DR when the business
continuity requirements justify the added cost and complexity.

## Recovery Time / Recovery Point Objectives (indicative)

| Scenario | RTO (indicative) | RPO (indicative) |
|---|---|---|
| Single EC2 instance failure | ~2 min (ASG replaces automatically) | N/A (stateless app tier) |
| RDS instance failure, Multi-AZ (prod) | ~1-2 min (automatic failover) | ~0 (synchronous replication) |
| RDS instance failure, single-AZ (dev/staging) | Manual restore, ~10-30 min | Up to the last automated backup / PITR window |
| DynamoDB table corruption | Minutes (PITR restore) | Up to the point-in-time chosen (35-day window) |
| Accidental S3 object deletion | Seconds (versioned restore) | 0 (previous version intact) |
| Full Terraform state loss | Minutes (S3 versioned state bucket) | 0 (every apply is a new state version) |
| Regional AWS outage | Not covered by this release | Not covered by this release - see "Regional Disaster Recovery Strategy" above |

These are indicative planning figures based on the mechanisms above,
not measured/tested SLAs - validate against your actual RTO/RPO
requirements with a real restore drill before relying on them.
