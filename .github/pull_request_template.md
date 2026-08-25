## Summary

<!-- What does this PR change, and why? -->

## Which phase/module does this touch?

- [ ] Networking (`networking.tf`, `modules/vpc`, `modules/security-groups`)
- [ ] Identity (`identity.tf`, `modules/iam`)
- [ ] Security (`security.tf`, `modules/kms`, `modules/guardduty`, `modules/security-hub`, `modules/inspector`)
- [ ] Compliance (`compliance.tf`, `modules/cloudtrail`, `modules/config`)
- [ ] IoT (`iot.tf`, `modules/iot`)
- [ ] Streaming (`streaming.tf`, `modules/kinesis`, `modules/lambda`)
- [ ] Storage (`storage.tf`, `modules/s3-data-lake`)
- [ ] Database (`database.tf`, `modules/dynamodb`, `modules/rds`)
- [ ] Analytics (`analytics.tf`, `modules/glue-athena`)
- [ ] Compute (`compute.tf`, `modules/compute`)
- [ ] Monitoring (`monitoring.tf`, `modules/monitoring`, `modules/sns`)
- [ ] Backup/DR (`backup.tf`, `modules/backup`)
- [ ] Docs only
- [ ] CI/tooling only

## Checklist

- [ ] `terraform fmt -recursive` run (or `pre-commit` handled it)
- [ ] `terraform validate` passes
- [ ] `tflint` passes (or new warnings are explained below)
- [ ] `checkov` passes (or new skips are added to `.checkov.yaml` with a reason)
- [ ] Updated `environments/*/terraform.tfvars` (all three, or explained why not) if a new variable was added
- [ ] Updated the relevant file under `docs/` if behavior changed
- [ ] Ran `terraform plan` against a real Dev account and reviewed the diff
- [ ] Considered cost impact (see `docs/cost-estimation.md`) if this changes an instance size/count or an `enable_*` default

## Plan output (Dev)

<!-- Paste the relevant part of `terraform plan -var-file=environments/dev/terraform.tfvars` -->

```

```
