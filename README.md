# gh-leinardi-iac

This repository manages my GitHub account infrastructure using **OpenTofu**.

The goal is to treat GitHub configuration (repositories, settings, labels, rulesets, etc.) as
**infrastructure as code**, so it stays:

- reproducible
- auditable
- version-controlled
- easy to evolve over time

The repository is intentionally public and opinionated, but the patterns used here are generic and
can be reused for other personal or organizational GitHub setups.

## 📦 What this repository manages

At the moment, this repository manages:

- GitHub repositories
  - creation (including template-based creation)
  - visibility
  - merge strategy settings
  - topics
  - basic repo settings (issues/wiki/projects, etc.)
  - archival behavior
- Repository templates (used at creation time)
- Issue labels (authoritative sync)
- GitHub Actions variables (repository level, additive)
- Actions policies (which workflows may run on `pull_request_target`)
- Deployment environments (branch and tag policies, reviewers, wait timer)
- Repository rulesets
  - default branch protection
  - the same protection on extra branches (a trunk that is not yet the default branch)
  - immutable tags

The scope may grow over time as more GitHub features are managed declaratively.

## 🗂️ High-level structure

```text
.
├── modules/
│   ├── github-repositories/      # Generic module: manages github_repository resources
│   ├── github-labels/            # Generic module: manages issue labels (authoritative or additive)
│   ├── github-actions-variables/ # Generic module: manages repo-level Actions variables
│   ├── github-actions-policies/  # Generic module: manages which events may start which workflows
│   ├── github-environments/      # Generic module: manages deployment environments and their policies
│   ├── github-rulesets/          # Generic module: manages rulesets (branch + tag)
│   └── github-repo-stack/        # Wrapper module: sensible defaults + composes the 6 modules above
│
├── stacks/
│   └── github-repos/              # Concrete GitHub account configuration
│       ├── repos.tf               # One module call per repository
│       ├── repos-templates.tf     # Template repositories
│       ├── defaults.tf            # Settings every repository starts from
│       ├── moved.tf               # moved blocks for renames still to be applied
│       ├── backend.tf             # Remote state configuration
│       ├── providers.tf           # Provider configuration
│       ├── variables.tf           # Stack inputs
│       └── versions.tf            # OpenTofu and provider versions
│
├── scripts/                       # `make login`: temporary R2 credentials from Bitwarden
├── .ai-code-review.yaml           # Settings of the automatic pull request review
├── .pre-commit-config.yaml        # Pre-commit checks (fmt, validate, lint, security, commit messages)
├── .tflint.hcl                    # TFLint configuration
├── AGENTS.md                      # Conventions and commit rules
└── README.md
```

### `modules/`

Contains reusable OpenTofu modules:

- **`github-repo-stack/`** is a wrapper module with sensible defaults that composes:

  - `github-repositories/`
  - `github-labels/`
  - `github-actions-variables/`
  - `github-actions-policies/`
  - `github-environments/`
  - `github-rulesets/`

This keeps the stack configuration readable and reduces “blast radius”: each repo is managed by its
own module call.

### `stacks/github-repos/`

This is the actual “deployment” for my GitHub account:

- declares repositories **one-by-one** in `repos.tf`
- applies defaults and optional per-repo overrides
- applies labels
- applies rulesets where supported

## 📐 Repository templates

This stack manages one or more **template repositories** via OpenTofu (see `repos-templates.tf`).

Templates are used when creating new repositories:

- default template for general repos
- specialized templates (e.g. GitHub Action templates)

Important: templates are only applied **at creation time**, as per GitHub behavior. The
configuration ignores future drift on the `template` block so plans stay stable.

## 🛡️ Rulesets and feature availability

Repository rulesets may not be available for all repository types and plans.

This stack supports a simple switch:

- rulesets are enabled for public repositories by default
- private repos can optionally be included via a toggle

This is controlled through the wrapper module via:

- `enable_rulesets_on_private` (default: `false`)

## 🔐 Authentication model

Changes are planned and applied locally; CI only lints the configuration and never runs `tofu plan`
or `tofu apply`.

- **GitHub**: authentication is handled via the GitHub CLI (`gh auth login`)
- **State backend**: `make login` mints temporary Cloudflare R2 credentials from a Bitwarden item
  into the `r2-gh-leinardi-iac` AWS profile, which every `tofu-*` target uses

No access tokens are committed to the repository.

## 🗄️ State management

The OpenTofu state is stored remotely using an S3-compatible backend.

This ensures:

- state is not stored in Git
- safe concurrent usage (locking)

## 🚀 Getting started

This repository is designed to be used via the provided `Makefile`.
All common operations (checks, initialization, planning, applying) are exposed as simple targets.

### Prerequisites

- OpenTofu
- `pre-commit`
- GitHub CLI (`gh`)
- Bitwarden CLI (`bw`) and Python 3, for `make login`
- Make
- Valid GitHub authentication (see below)

### Initial setup

Clone the repository and install the pre-commit hooks:

```bash
make pre-commit-install
```

Run all checks locally:

```bash
make check
```

### Authentication

Authenticate via GitHub CLI, then mint the state backend credentials:

```bash
gh auth login
make login
```

### OpenTofu workflow

Initialize:

```bash
make tofu-init
```

Preview changes:

```bash
make tofu-plan
```

Apply:

```bash
make tofu-apply
```

## ➕ Managing repositories

Repositories are declared one-by-one in `stacks/github-repos/repos.tf` using the wrapper module
`github-repo-stack`.

### Create a new repository (without a template)

Add a new module block:

```hcl
module "repo_new_repo" {
  source = "../../modules/github-repo-stack"

  repo_name    = "new-repo"
  description  = "My new repository"
  visibility   = "private"
  topics       = ["opentofu", "automation"]

  # Labels and rulesets are enabled by default (with sensible defaults).
}
```

Then run:

```bash
make tofu-plan
make tofu-apply
```

### Create a new repository using a template

Use the `template` input (creation-time only):

```hcl
module "repo_new_repo_from_template" {
  source = "../../modules/github-repo-stack"

  repo_name    = "new-repo-from-template"
  description  = "Repo created from template"
  visibility   = "public"

  template = {
    owner      = var.github_owner
    repository = github_repository.default_template.name
  }
}
```

### Manage GitHub Actions variables

Repository-level Actions variables are declared inline on the repo's module block via
`actions_variables`. Names are normalized to uppercase and multiline values are supported
through HCL heredoc syntax:

```hcl
module "repo_new_repo" {
  source = "../../modules/github-repo-stack"

  repo_name = "new-repo"

  actions_variables = {
    SINGLE_LINE = "value"
    MULTI_LINE  = <<-EOT
      line one
      line two
    EOT
  }
}
```

Management is additive: variables created outside OpenTofu are left untouched, and removing
an entry here deletes only that variable.

⚠️ This repository is public: `actions_variables` is for non-sensitive values only.
Secrets must never be committed here.

### Manage deployment environments

A workflow job that names an `environment:` gets it created by GitHub on first use, with no rules.
Declare it on the repo's module block via `environments` to give it rules. The most common one
limits which refs may deploy, so a release job holding write permissions and the environment's
secrets never runs from another branch, while the release stays unattended:

```hcl
module "repo_new_repo" {
  source = "../../modules/github-repo-stack"

  repo_name = "new-repo"

  environments = {
    release = { deployment_branches = ["main"] }
  }
}
```

Every setting is optional: `deployment_branches` and `deployment_tags` (name patterns), or
`protected_branches`; `reviewer_users` and `reviewer_teams` (numeric IDs) with
`prevent_self_review`; `wait_timer` (minutes); and `can_admins_bypass`, which defaults to `false`
so the rules hold for admins too. `modules/github-environments/README.md` documents each one. An
environment removed from the map is deleted, with its secrets.

### Import an existing repository

1. Add a module block for the repo (typically set `template = null` unless you created it from a
   template):

```hcl
module "repo_existing_repo" {
  source = "../../modules/github-repo-stack"

  repo_name   = "existing-repo"
  visibility  = "public"
  description = "Existing repo managed by OpenTofu"
}
```

1. Import the repository into the state:

```bash
make tofu-command TOFU_ARGS="import 'module.repo_existing_repo.module.repo.github_repository.this[\"existing-repo\"]' existing-repo"
```

1. Plan/apply:

```bash
make tofu-plan
make tofu-apply
```

If you already have labels or rulesets on that repo, the next plan will reconcile them to match the
configuration (labels are authoritative by default).

## 🧰 Maintenance helpers

- Update shared Makefile snippets:

  ```bash
  make mk-common-update
  ```

- Update pre-commit hook versions:

  ```bash
  make pre-commit-autoupdate
  ```

- Clean local OpenTofu artifacts:

  ```bash
  make tofu-clean
  ```

  (Use `tofu-clean-all` for a more aggressive cleanup.)

## 🤝 Commits and security

Commits follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) with a scope,
checked by the `commit-msg` hook that `make pre-commit-install` installs and by CI on every pull
request; [`AGENTS.md`](AGENTS.md) has the rules. To report a vulnerability, see
[`SECURITY.md`](SECURITY.md).
