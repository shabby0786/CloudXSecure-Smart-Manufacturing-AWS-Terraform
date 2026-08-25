# =====================================================================
# .tflint.hcl
# TFLint configuration - runs against the root module and each module
# individually (see .github/workflows/terraform.yml). The aws ruleset
# catches provider-specific mistakes (invalid instance types,
# deprecated arguments, etc.) that plain `terraform validate` cannot.
# =====================================================================

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "aws" {
  enabled = true
  version = "0.35.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

rule "terraform_naming_convention" {
  enabled = true
  format  = "snake_case"
}

rule "terraform_documented_variables" {
  enabled = true
}

rule "terraform_documented_outputs" {
  enabled = true
}

rule "terraform_typed_variables" {
  enabled = true
}

rule "terraform_unused_declarations" {
  enabled = true
}

rule "terraform_comment_syntax" {
  enabled = true
}

config {
  format               = "compact"
  module               = true
  force                = false
  disabled_by_default  = false
}
