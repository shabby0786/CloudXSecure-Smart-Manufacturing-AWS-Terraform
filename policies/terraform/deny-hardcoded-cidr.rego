# =====================================================================
# deny-hardcoded-cidr.rego
# Example conftest/OPA policy: security group rules should reference a
# variable for their CIDR, not a hardcoded 0.0.0.0/0 outside of the
# ALB's public listener ports (80/443). Illustrative only.
# =====================================================================

package main

deny[msg] {
	resource := input.resource.aws_security_group[name]
	rule := resource.ingress[_]
	rule.cidr_blocks[_] == "0.0.0.0/0"
	rule.from_port != 80
	rule.from_port != 443
	msg := sprintf("security group '%s' allows 0.0.0.0/0 on a non-web port (%d)", [name, rule.from_port])
}
