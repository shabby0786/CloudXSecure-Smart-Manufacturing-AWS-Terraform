# policies/

Reusable policy-as-code artifacts referenced from `docs/security.md`.
These are **not** wired into Terraform automatically - they're a
starting library for extending `.checkov.yaml` and CI beyond the
baseline as the platform matures.

- `iam/` - standalone least-privilege IAM policy document examples
  (JSON) for common access patterns not already covered by
  `modules/iam/`, useful as a reference when adding a new role.
- `checkov/` - custom Checkov check definitions (Python), for rules
  specific to this project that aren't part of Checkov's built-in set.
- `terraform/` - Sentinel/OPA-style policy snippets for use with
  Terraform Cloud/Enterprise or `conftest`, if this project is ever
  adopted into an org that runs policy-as-code gates beyond Checkov.
