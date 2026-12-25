# AGENTS.md

## What this is

The OpenTofu configuration of the `leinardi` GitHub account: repositories and their settings, issue
labels, repository-level Actions variables, and rulesets (default-branch protection, immutable
tags). `stacks/github-repos/` is the one stack; it declares each repository as a call to the wrapper
module `modules/github-repo-stack`, which composes the generic modules next to it. The state lives
in a Cloudflare R2 bucket (S3 backend, lockfile locking). [`README.md`](README.md) is the
user-facing guide.

**`main` is not deployed by CI.** Nothing in `.github/workflows/` runs `tofu plan` or `tofu apply`:
a change reaches GitHub only when the owner applies it locally. There are no releases.

## Common commands

```bash
make check               # pre-commit on all files (tofu fmt/validate/docs/tflint/trivy, ruff, mypy, actionlint, markdownlint, …)
make check-stage         # pre-commit on the staged files only
make pre-commit-install  # installs the pre-commit and commit-msg hooks
make login               # mints temporary R2 credentials (Bitwarden) into the r2-gh-leinardi-iac AWS profile
make tofu-init           # tofu init in stacks/github-repos
make tofu-plan           # tofu plan, saved for tofu-apply
make tofu-apply          # applies the saved plan: changes the real GitHub account
make help                # lists every target
```

Before calling a change done, run `make check`. `make tofu-plan` needs `make login` and
`gh auth login` first; read the plan before anything is applied. **Never run `make tofu-apply` (or
`tofu apply`/`destroy`/`import`/`state` through `tofu-command`) unless the owner asked for it in
this conversation**: it changes live repositories.

The Makefile pulls shared snippets from `leinardi/make-common@v1` into `.mk/` on first run. To
refresh: `make mk-common-update`. Project targets live in the local `.mk/*.mk` files listed in
`MK_LOCAL_FILES` (`login.mk`), never as recipes in the Makefile. `stacks/github-repos/Makefile` is a
symlink to the root one, so the targets also work from the stack directory.

## Layout

| Path | What lives there |
| --- | --- |
| `stacks/github-repos/repos.tf` | one `module "repo_<name>"` block per repository |
| `stacks/github-repos/repos-templates.tf` | the template repositories, used only when a repository is created |
| `stacks/github-repos/defaults.tf` | `local.repo_defaults`, the settings every repository starts from |
| `stacks/github-repos/moved.tf` | `moved` blocks for renames still to be applied |
| `stacks/github-repos/imports.tf` | `import` blocks for resources created by hand, still to be applied |
| `stacks/github-repos/.trivyignore` | accepted Trivy findings for the stack, each with a reason |
| `modules/github-repo-stack/` | wrapper module: defaults plus the six modules below |
| `modules/github-{repositories,labels,actions-variables,actions-policies,environments,rulesets}/` | generic modules, one resource family each |
| `scripts/r2_login.py`, `scripts/bw_fields.py` | `make login`: Bitwarden item to temporary R2 credentials |
| `.license-headers.conf` | which files carry the MIT license header, read by the `check-license-headers` hook |
| `.github/workflows/ci.yaml` | `pre-commit-all` and `ci-result` on pull requests and pushes to `main`; the reviewdog jobs and `conventional-commits` on pull requests |
| `.github/workflows/pre-commit-warmup.yaml` | refreshes the pre-commit cache on `main` when the hook config changes and weekly, pruning older entries |
| `.github/workflows/ai-review.yaml`, `.ai-code-review.yaml` | ai-code-review on every pull request, and its settings |
| `.agents/skills/` | project skills; `.claude/skills` is a symlink to it |

## Conventions

- **A rename is a `moved` block, not an edit.** `github-repo-stack` keys its resources by
  `repo_name`, so changing the name alone plans a destroy and create of the repository. Add both
  `moved` blocks (module address and `for_each` key) to `moved.tf`, as the existing ones do, and
  delete them once applied.
- **Labels are authoritative by default**: a label removed from `default_labels` (in
  `modules/github-repo-stack/variables.tf`) is deleted from every repository that uses the defaults,
  with its assignments, and so is a label someone created by hand. Per-repository additions or
  changes go in `label_overrides`.
- **Required checks must always report.** `default_branch_required_checks` and the
  `required_checks` of `extra_protected_branches` name CI job names. A job
  gated on `github.event_name == 'pull_request'` never reports on a run fired by `workflow_dispatch`
  (for example a release bump pull request opened with `GITHUB_TOKEN`), so requiring it can leave
  such pull requests unmergeable: say in a comment why each required check always runs, as
  `repo_adversarial_review_loop` does. `default_branch_required_app_checks` names checks that one App
  reports, by its App ID: use it when a workflow must not be able to fake the check.
- **Rulesets apply to public repositories only** unless `enable_rulesets_on_private` is set: private
  repositories on GitHub Free have no rulesets.
- **The repository is public.** `actions_variables` holds non-sensitive values only; secrets are
  never committed, not even in a test or an example.
- `template` is read at creation only (`ignore_changes`), and `archive_on_destroy` archives a
  repository removed from the config instead of deleting it.
- **Every code file carries the MIT header**: `.tf`, shell and Python scripts, the Makefile and the
  local `.mk` files, with the year of the file's first commit. Copy it from any `.tf` file (IntelliJ:
  the MIT copyright profile). `leinardi/make-common`'s `check-license-headers`, an always-run
  pre-commit hook configured in `.license-headers.conf`, fails on a governed file without it; the
  make-common files and the bootstrap script carry make-common's own header and are exempt.
- Pin every action and reusable workflow by full commit SHA, with the version in a trailing comment
  (`@<sha> # vX.Y.Z`), except `leinardi/ai-code-review`, called at `@v1`; give every workflow a
  top-level `permissions: contents: read` and widen it only on the job that needs more; pass `${{ }}`
  expressions into `run:` scripts through `env:`; name workflow files `.yaml`.

## Generated or vendored: never hand-edit

- The module and stack `README.md` content between the `PRE-COMMIT-OPENTOFU DOCS HOOK` markers:
  written by the `tofu_docs` hook (terraform-docs). Edit the variables' descriptions instead. Its
  long lines are table rows, which markdownlint's line-length rule exempts.
- `.terraform.lock.hcl`: written by `tofu init` (the `tofu_validate` hook runs it); change provider
  versions in `versions.tf` and let `tofu init -upgrade` rewrite the lock file.
- The make-common files, `.mk/{help,pre-commit,opentofu,password}.mk` (the Makefile's
  `MK_COMMON_FILES`) and `scripts/bootstrap-mk-common.sh`: refreshed by `make mk-common-update`; a
  change goes upstream to `leinardi/make-common` first.

## Validation matrix

Run before calling an edit done. `make check` (every hook over every file, the same run as CI's
`pre-commit-all` job) applies to every row.

| You edited | Run |
| --- | --- |
| `stacks/**`, `modules/**` | `make check`; `make tofu-plan` (needs `make login` and `gh auth login`), read every destroy, replace and label deletion |
| `modules/*/variables.tf` | `make check` regenerates the module README; commit it with the change |
| `scripts/*.py` | `make check` (ruff, mypy) |
| `.license-headers.conf` | `make check`; strip one governed file's header and confirm the check names it |
| `.github/workflows/**` | `pre-commit run actionlint --all-files`; reason through each trigger: pull request, push, dispatch, schedule |
| `.pre-commit-config.yaml`, `Makefile`, `.mk/login.mk` | `make check`, `make help` |
| `*.md` | `make check` (markdownlint: prose wraps at 100 columns, tables, code and headings exempt) |

## Pull request reviews

[ai-code-review](https://github.com/leinardi/ai-code-review) reviews every pull request with Claude
(`.github/workflows/ai-review.yaml`, settings in `.ai-code-review.yaml`; the versions on `main`
count). The App `leinardi-ai-review-public` posts the results. It replaces CodeRabbit: do not comment
`@coderabbitai` any more.

- **It starts by itself** when a pull request is opened, marked ready or pushed to. Comment `/review`,
  with nothing else in the comment, to get a review again or after a failed one. Every review uses the
  maintainer's Claude plan, so push finished work, not every small step.
- **One comment is the summary**, edited after each round: the result, the open findings and a prompt
  with all of them. New findings on the diff also get inline comments. Older reviews are hidden.
- **Check each finding against the code.** Fix it, or answer in its conversation why it does not hold:
  the next round reads the answer. Conversations about fixed findings are resolved automatically.
- **The required check `ai-code-review (main)`** is green when nothing blocks the merge, yellow while
  there is no result, and red for blocking findings or a failed review; its text gives the reason.
- **Approvals:** the App approves the maintainer's pull requests when nothing blocks them. It never
  approves those of bots, such as Dependabot, or from forks: they get the comment, the check and,
  where something blocks, a request for changes, and the maintainer decides. A fork's pull request
  needs a `/review` from the maintainer for each commit.
- A push makes the approval outdated, and a pull request has to be up to date with `main`: update it
  once, right before the merge.

## Commit messages

All commits MUST be Conventional Commits 1.0.0 **with a scope**:
`<type>(<scope>)[!]: <description>`, optional blank-line body and footers. Use the repository or
module as the scope (`runhold`, `rulesets`, `labels`, `stack`), or `ci`, `make`, `docs`, `deps` for
the rest. Enforced by the `conventional-pre-commit` `commit-msg` hook (`--force-scope`, installed by
`make pre-commit-install`) and by the `conventional-commits` CI job on pull requests. Breaking
changes use `!` before `:` or a `BREAKING CHANGE:` footer.

This repository has no releases: the history is the changelog. Pick the type by what changes on
GitHub once applied: `feat` for a newly managed repository or setting, `fix` for a correction,
`refactor` for a change whose plan is empty, `docs`/`chore`/`ci` when nothing applied changes.
Examples: `feat(runhold): manage the repository`,
`fix(rulesets): require conventional-commits on the default branch`. Every commit of a pull request
lands on `main` (merge commits only), so every commit counts, not just the pull request title.

## Project skills

Skills live in `.agents/skills/` (symlinked as `.claude/skills`). Load `adversarial-review` for any
review request ("review my diff", "is this ready to merge").
