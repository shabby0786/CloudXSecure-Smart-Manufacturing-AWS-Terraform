# policies/checkov/

Custom Checkov checks specific to this project, beyond Checkov's
built-in AWS rule set. Load them with:

```bash
checkov -d . --config-file .checkov.yaml --external-checks-dir policies/checkov
```

(Not wired into `.github/workflows/security-scan.yml` by default -
add `--external-checks-dir policies/checkov` to that workflow once you
add checks here you want enforced in CI.)
