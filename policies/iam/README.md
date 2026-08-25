# policies/iam/

Example least-privilege IAM policy documents, for reference when
adding a new role to `modules/iam/`. None of these are applied by
Terraform automatically - copy the pattern into a proper
`data "aws_iam_policy_document"` block in the relevant module instead
of referencing these JSON files directly.
