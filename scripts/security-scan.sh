#!/usr/bin/env bash
# =====================================================================
# security-scan.sh
# Runs the same static security/lint checks CI runs, locally.
# Requires: tflint, checkov (pip install checkov --break-system-packages)
# =====================================================================

set -euo pipefail

echo ">> tflint --init"
tflint --init

echo ">> tflint (root)"
tflint --config="$(pwd)/.tflint.hcl" --chdir=.

echo ">> tflint (every module)"
for dir in modules/*/; do
  echo "   - ${dir}"
  tflint --config="$(pwd)/.tflint.hcl" --chdir="${dir}"
done

echo ">> checkov"
checkov -d . --config-file .checkov.yaml

echo "Security scan complete."
