# Contributing

## Before you start

Read [docs/architecture.md](docs/architecture.md) first - it explains
the business problem and design decisions behind this platform, so
changes stay consistent with the rest of the project instead of
working around it.

## Local setup

```bash
brew install terraform tflint          # or your OS's package manager
pip install checkov pre-commit --break-system-packages

# Enable local pre-commit hooks (fmt/validate/tflint/checkov on every commit)
pre-commit install
```

## Making a change

1. **One concern per file, one file per concern** - root config is
   split by phase (`networking.tf`, `streaming.tf`, `database.tf`,
   etc.) and larger modules are split into named files (e.g.
   `modules/compute/alb.tf` + `waf.tf` + `launch-template.tf` +
   `asg.tf`). Follow that pattern rather than dumping everything back
   into a single `main.tf`.
2. **Every variable needs a `description`** - enforced by TFLint's
   `terraform_documented_variables`/`terraform_documented_outputs`
   rules (see `.tflint.hcl`).
3. **Naming convention**: `<resource-type-abbrev>-${local.name_prefix}-<qualifier>`
   for anything that allows hyphens. Two categories need the
   hyphen-free `local.name_prefix_underscored` instead: RDS database
   names and Glue database names (see `CHANGELOG.md`'s "Fixed" section
   for why this matters - it's a real AWS constraint, not a style
   choice). AWS also caps several resource names at exactly 32
   characters (ALB, target groups) - see `modules/compute/alb.tf` for
   the `substr()` pattern used to stay safe regardless of
   `project_name` length.
4. Run before committing (or just let `pre-commit` do it automatically):
   ```bash
   terraform fmt -recursive
   terraform init -backend=false && terraform validate
   tflint --init && tflint --chdir=.
   checkov -d . --config-file .checkov.yaml
   ```
5. Update the relevant doc in `docs/` if you changed behavior a reader
   of that doc would need to know about (especially `security.md` for
   anything touching IAM/network/secrets, and `cost-estimation.md` for
   anything changing an instance size/count or an `enable_*` default).

## Adding a new module

1. `modules/<name>/` with at minimum `variables.tf` + `outputs.tf`,
   splitting resources into topic-named files once the module grows
   past ~100 lines (see `modules/iam/` for an example: `lambda-role.tf`
   + `ec2-role.tf` + `firehose-role.tf` + `iot-role.tf`).
2. Wire it into the appropriate root phase file (or create a new one
   if it's a genuinely new phase) - never re-introduce a monolithic
   root `main.tf`.
3. Add its outputs to root `outputs.tf` if they're useful to the
   person running `terraform apply`.
4. Add any new variables to **all three** `environments/*/terraform.tfvars`
   files and to `terraform.tfvars.example`, or give them a sensible
   `default` in `variables.tf` if per-environment tuning isn't needed.
5. If the new module publishes findings/notifications via EventBridge
   to the shared SNS topic, add the corresponding principal to
   `modules/sns/topic-policy.tf` - EventBridge targets fail silently
   (no Terraform error) without this.
6. If the new module is optional/expensive, add an `enable_<name>`
   variable following the existing pattern (`enable_rds`,
   `enable_compute`, `enable_guardduty`, etc.) rather than making it
   unconditionally deployed.

## Pull requests

Use the PR template - fill in what changed and why, and confirm you
ran the checks in step 4 above. CI (`.github/workflows/terraform.yml`
+ `security-scan.yml`) re-runs all of them automatically.

## Cutting a release

1. Bump the version in `./VERSION` (plain semver, e.g. `1.1.0`) on a
   branch.
2. Add a new `## [x.y.z] - <date>` section at the top of
   `CHANGELOG.md` describing what changed.
3. Open a PR - CI runs the normal fmt/validate/tflint/checkov checks.
4. Merge to `main`. `.github/workflows/release.yml` detects the
   `VERSION` change, re-validates, creates the `vX.Y.Z` git tag, and
   publishes a GitHub Release using that CHANGELOG section as the
   release notes.

This repo already ships with an initial commit and a `v1.0.0` tag
(see `git log` / `git tag` after cloning) - after adding your GitHub
remote, `git push && git push --tags` publishes both immediately.
