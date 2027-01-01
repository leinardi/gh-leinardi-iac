# MIT License
#
# Copyright (c) 2025 Roberto Leinardi
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

locals {
  # Template objects used at creation-time
  default_template = {
    owner                = var.github_owner
    repository           = github_repository.default_template.name
    include_all_branches = false
  }

  # The review of every pull request by leinardi/ai-code-review, for a repository that has its caller
  # (ai-review.yaml) and .ai-code-review.yaml with approve switched on. Apply it only once both are on the
  # default branch: the check is named after that branch, and only the App leinardi-ai-review-public
  # (6367535) can report it. It does not report by itself on a pull request that GITHUB_TOKEN opens,
  # such as a release bump, which is merged with the owner's bypass.
  ai_review = {
    workflows     = [".github/workflows/ai-review.yaml"]
    main_checks   = { "ai-code-review (main)" = 6367535 }
    master_checks = { "ai-code-review (master)" = 6367535 }
  }
}

module "repo_adversarial_review_loop" {
  source = "../../modules/github-repo-stack"

  repo_name   = "adversarial-review-loop"
  description = "Claude Code plugin that gates every phase commit on an external adversarial review: a fresh, isolated reviewer process must pass the exact tree before the commit is allowed."
  topics      = ["claude-code", "claude-code-plugin", "code-review", "opencode", "hooks", "python", "quality-gate"]

  # Gate merges on the CI job that runs `make test` (.github/workflows/ci.yaml).
  # Only `test` -- the reviewdog jobs in that workflow are gated on the event being a
  # pull_request, so they never run on the workflow_dispatch that release.yaml fires at
  # its own bump PR (a GITHUB_TOKEN-authored PR does not fire pull_request). Requiring
  # one of them would leave every release PR permanently unmergeable.
  default_branch_required_checks = ["test"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml opens its version-bump pull request with GITHUB_TOKEN.
  actions_can_create_pull_requests = true

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_ai_code_review" {
  source = "../../modules/github-repo-stack"

  repo_name   = "ai-code-review"
  description = "GitHub Action that reviews pull requests with Claude: incremental rounds, inline findings and approvals, built on anthropics/claude-code-action."
  topics      = ["github-actions", "code-review", "claude", "claude-code", "pull-requests", "reusable-workflows"]
  template    = local.default_template

  homepage_url = "https://leinardi.github.io/ai-code-review/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded; it runs with `if: always()` on every pull request, push to main and dispatch, so it
  # always reports. The reviewdog jobs are pull_request-only and must not be required.
  default_branch_required_checks = ["ci-result"]

  # The review of every pull request, from the App leinardi-ai-review-public (6367535) and nobody else.
  # It reports once ai-review.yaml has approve switched on: apply this after that.
  default_branch_required_app_checks = { "ai-code-review (main)" = 6367535 }

  # For the caller that will make it review its own pull requests.
  pull_request_target_workflows = [".github/workflows/ai-review.yaml"]

  # docs.yaml's deploy job runs in github-pages: only main may deploy to it.
  environments = {
    "github-pages" = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

# Where ai-code-review is tried before any real repository uses it: test pull requests, forks and
# Dependabot runs. Public, because GitHub's fork rules differ on a private repository. It keeps the
# standard rulesets, to show whether the reviewer's approval satisfies them.
module "repo_ai_code_review_sandbox" {
  source = "../../modules/github-repo-stack"

  repo_name   = "ai-code-review-sandbox"
  description = "Test pull requests for leinardi/ai-code-review. Nothing here is meant to be used."
  topics      = ["github-actions", "sandbox"]

  # The callers of the reviewer, and the probe that reports what each kind of run can see.
  pull_request_target_workflows = [
    ".github/workflows/context-probe.yaml",
    ".github/workflows/ai-review.yaml",
    ".github/workflows/ai-review-minimal.yaml",
  ]

  # The reviewer approves only where its own check is required too, from its App and nobody else. 6363243
  # is the App leinardi-ai-code-review. The probe reports on every pull request.
  default_branch_required_checks     = ["context (pull_request)"]
  default_branch_required_app_checks = { "ai-code-review (main)" = 6363243 }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_awtrix_controller" {
  source = "../../modules/github-repo-stack"

  repo_name = "awtrix-controller"

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded, so it is the only check of CI to require. CI runs on every pull request and push to the
  # default branch with no path filter, so it always reports.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's publishing jobs run in this environment. The release is dispatched by hand with
  # no reviewers, so its one rule is that only main may deploy to it: the workflow's guard job is
  # the first line, this the one a changed workflow on another branch cannot remove.
  environments = {
    release = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_bitgauge" {
  source = "../../modules/github-repo-stack"

  repo_name   = "bitgauge"
  description = "Self-hosted, browser-based network speed test for LAN, homelab and VPN links."
  topics      = ["speedtest", "network", "bandwidth", "bufferbloat", "self-hosted", "homelab", "rust", "vue"]

  homepage_url = "https://leinardi.github.io/bitgauge/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  auto_init        = false
  license_template = null

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded, so it is the only check of CI to require. The reviewdog annotation jobs stay outside it.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's release job reads the dhi.io credentials, pushes the tag and publishes the
  # image from this environment. The release is dispatched by hand with no reviewers, so its one
  # rule is that only main may deploy to it: the workflow's guard job is the first line, this the
  # one a changed workflow on another branch cannot remove.
  #
  # docs.yaml's deploy job runs in github-pages, which GitHub created on the first deploy attempt
  # (imported into the state): only main may deploy to it.
  environments = {
    "github-pages" = { deployment_branches = ["main"] }
    release        = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_cautes" {
  source = "../../modules/github-repo-stack"

  repo_name   = "cautes"
  description = "Stress-test the processor and the memory of a Linux machine, watch it, and get a verdict."
  topics      = ["stress-test", "cpu", "memory", "hardware", "linux", "gtk", "libadwaita", "rust", "flatpak", "flathub"]

  homepage_url = "https://leinardi.github.io/cautes/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  # Imported into the state: the repository already exists and is licensed GPL-3.0-or-later. It was
  # leinardi/gst, renamed on the web before the import (the application is renamed Cautes at
  # 1.0.0), and a mirror of gitlab.com/leinardi/gst before that. GitHub redirects the old name, so
  # no repository may ever be created as leinardi/gst again.
  auto_init        = false
  license_template = null

  # The trunk is main, the default branch (the rewrite's rust-rewrite, renamed at M8; the legacy
  # master goes). ci-result always reports on it: ci.yaml runs on every pull request and on
  # workflow_dispatch, and its ci-result job is `if: always()`, so the release bump pull request
  # (opened with GITHUB_TOKEN, CI dispatched on its branch) gets it too.
  default_branch_required_checks = ["ci-result"]

  # The review of every pull request, from the App leinardi-ai-review-public (6367535) and nobody else.
  # Apply this once ai-review.yaml and .ai-code-review.yaml, with approve switched on, are on main. It
  # does not report by itself on the release bump pull request, which GITHUB_TOKEN opens: make release
  # merges that one as an admin.
  default_branch_required_app_checks = { "ai-code-review (main)" = 6367535 }

  # The caller of leinardi/ai-code-review.
  pull_request_target_workflows = [".github/workflows/ai-review.yaml"]

  # release.yaml's version-bump-pr opens the bump pull request with GITHUB_TOKEN. No environment:
  # the release holds no secret, as the Flathub pull request is opened with the maintainer's own gh
  # login (cautes docs/internal/release.md, "The Flathub pull requests").
  actions_can_create_pull_requests = true

  # docs.yaml's deploy job runs in github-pages, which GitHub created when Pages was enabled: only
  # main may deploy to it (imported into the state).
  environments = {
    "github-pages" = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_ddwrt_r7000" {
  source = "../../modules/github-repo-stack"

  repo_name  = "ddwrt-r7000"
  visibility = "private"
  template   = local.default_template

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_runhold" {
  source = "../../modules/github-repo-stack"

  repo_name   = "runhold"
  description = "An IaC-safe runtime console for Docker Swarm and Compose: observe runtime state and intervene safely, without touching declared deployment intent."
  topics      = ["docker-swarm", "docker-compose", "docker", "operations", "rust", "vue"]
  template    = local.default_template

  homepage_url = "https://leinardi.github.io/runhold/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded; it runs with `if: always()` on every pull request, push to main and dispatch, so it
  # always reports. integration (.github/workflows/integration.yaml) is that workflow's one job,
  # which the release also gates on. Neither workflow filters its triggers by path: a pull request
  # that changes only documentation or the web UI skips the heavy work inside the jobs, so both
  # checks still report. The reviewdog jobs are pull_request-only and must not be required.
  default_branch_required_checks = ["ci-result", "integration"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's release job runs in this environment. The release is dispatched by hand with no
  # reviewers, so its one rule is that only main may deploy to it: the workflow's guard job is the
  # first line, this the one a changed workflow on another branch cannot remove.
  #
  # docs.yaml's deploy job runs in github-pages: only main may deploy to it.
  environments = {
    "github-pages" = { deployment_branches = ["main"] }
    release        = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_dotfiles" {
  source = "../../modules/github-repo-stack"

  repo_name  = "dotfiles"
  visibility = "private"

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_gh_composite_actions" {
  source = "../../modules/github-repo-stack"

  repo_name   = "gh-composite-actions"
  description = "Shared GitHub composite actions for the leinardi repositories: tool setup, release versioning, CI-green gates, image scanning, toolchain records and cache pruning."
  topics      = ["github-actions", "composite-actions", "ci", "release-automation"]
  template    = local.default_template

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded, so it is the only check of CI to require.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_gh_leinardi_iac" {
  source = "../../modules/github-repo-stack"

  repo_name   = "gh-leinardi-iac"
  description = "OpenTofu-managed GitHub repositories, templates, and rulesets for the leinardi account"
  topics      = ["opentofu", "automation"]

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded; it runs on every pull request, push to main and dispatch (if: always()), so it is
  # the only check of CI to require.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_gh_reusable_workflows" {
  source = "../../modules/github-repo-stack"

  repo_name   = "gh-reusable-workflows"
  description = "Reusable GitHub Actions workflows for my projects."
  topics      = ["github-actions", "reusable-workflows", "ci"]

  # ci-result (.github/workflows/local-ci.yaml) needs every other local-ci.yaml job and fails unless each
  # succeeded, so it is the only check of CI to require. CI runs on every pull request and push to the
  # default branch with no path filter, so it always reports.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_gha_pre_commit_reviewdog_actions" {
  source = "../../modules/github-repo-stack"

  repo_name   = "gha-pre-commit-reviewdog-actions"
  description = "Monorepo for GitHub Actions that run pre-commit hooks and comment results on PRs using reviewdog."
  topics = [
    "github-actions",
    "pre-commit",
    "reviewdog",
    "actionlint",
    "ansible-lint",
    "hooks",
    "markdownlint-cli2",
    "mypy",
    "prettier",
    "rain-format",
    "ruff",
    "shellcheck",
    "sqlfluff",
    "tofu-docs",
    "tofu-fmt",
    "tofu-tflint",
    "tofu-trivy",
    "yamllint",
  ]

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded, so it is the only check of CI to require. CI runs on every pull request and push to the
  # default branch with no path filter, so it always reports.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_gnome_shell_extension_monmux" {
  source = "../../modules/github-repo-stack"

  repo_name   = "gnome-shell-extension-monmux"
  description = "GNOME Shell extension that switches supported monitors between video inputs from the top panel, through the monmux CLI. It takes no decision of its own: monmux identifies each monitor and refuses anything its catalog does not enable."
  topics = [
    "gnome-shell-extension",
    "gnome-shell",
    "gnome",
    "gjs",
    "javascript",
    "monitor",
    "monitor-control",
    "input-switching",
    "ddc",
    "ddc-ci",
    "monmux",
    "linux",
  ]

  # The repository is created empty and the existing local history is pushed
  # into it. auto_init would land an initial commit carrying the module's
  # default MIT LICENSE, which is both the wrong licence for this project --
  # extensions.gnome.org expects GPL-2.0-or-later, and that is what every source
  # file's header says -- and a commit the local `main` does not descend from,
  # so the first push would need a force or a merge.
  auto_init        = false
  license_template = null

  label_overrides = {
    # This repository is only the extension. Anything about which monitor may be
    # switched, and how, belongs to leinardi/monmux, and redirecting is the most
    # common triage action here -- the issue templates route on it too.
    "upstream" = {
      description = "Belongs to leinardi/monmux, not to the extension"
      color       = "#C5DEF5"
    }
    "translations" = {
      description = "Translations and localisation"
      color       = "#0E8A16"
    }
  }

  # Gate merges on the job that runs lint, type-check, tests, the schema and the
  # packed bundle (.github/workflows/ci.yaml). The reviewdog jobs comment on a
  # pull request rather than gate it.
  default_branch_required_checks = ["extension"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_gotilert" {
  source = "../../modules/github-repo-stack"

  repo_name   = "gotilert"
  description = "A small Gotify-compatible HTTP shim that forwards messages to Alertmanager."
  topics      = ["alertmanager", "gotify", "monitoring", "rust"]
  template    = local.default_template

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded; it runs with `if: always()` on every pull request, push to main and dispatch, so it
  # always reports. The reviewdog jobs are pull_request-only and must not be required.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's publishing jobs run in this environment, which an earlier release run created
  # (imported into the state). The release is dispatched by hand with no reviewers, so its one rule
  # is that only main may deploy to it: the workflow's guard job is the first line, this the one a
  # changed workflow on another branch cannot remove.
  environments = {
    release = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_gtk_rs_skills" {
  source = "../../modules/github-repo-stack"

  repo_name   = "gtk-rs-skills"
  description = "Agent skills and reference docs for building modern GTK 4 + libadwaita apps in Rust with gtk-rs: development guide, project scaffolding and code review."
  topics      = ["gtk", "gtk4", "gtk-rs", "libadwaita", "gnome", "rust", "claude-code", "claude-code-plugin", "agent-skills"]

  # Created empty: the existing local tree (with its own LICENSE) is pushed as the first commit.
  auto_init        = false
  license_template = null

  # ci-result (.github/workflows/ci.yaml) runs on pull_request, push and workflow_dispatch with
  # `if: always()`, so it reports on every run, including the dispatch release.yaml fires at its
  # GITHUB_TOKEN-authored bump PR. The reviewdog jobs are pull_request-only and must not be required.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml opens its version-bump pull request with GITHUB_TOKEN.
  actions_can_create_pull_requests = true

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_gx52" {
  source = "../../modules/github-repo-stack"

  repo_name   = "gx52"
  description = "Control the LEDs and MFD of the Logitech (Saitek) X52 and X52 Pro H.O.T.A.S. on Linux."
  topics      = ["x52", "x52-pro", "hotas", "joystick", "saitek", "logitech", "flight-simulator", "linux", "gtk", "flatpak", "flathub"]

  homepage_url = "https://leinardi.github.io/gx52/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  # Imported: the repository already exists, was formerly a mirror of gitlab.com/leinardi/gx52, and
  # is licensed GPL-3.0-or-later.
  auto_init        = false
  license_template = null

  # The trunk is main, the default branch (the rewrite's rust-rewrite, renamed at M9; the legacy
  # master is gone). ci-result always reports on it: ci.yaml runs on every pull request and on
  # workflow_dispatch, and its ci-result job is `if: always()`, so the release bump pull request
  # (opened with GITHUB_TOKEN, CI dispatched on its branch) gets it too.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's version-bump-pr opens the bump pull request with GITHUB_TOKEN. No environment:
  # the release holds no secret, as the Flathub pull request is opened with the maintainer's own gh
  # login (gx52 docs/release.md, "The Flathub pull requests").
  actions_can_create_pull_requests = true

  # docs.yaml's deploy job runs in github-pages, which GitHub created when Pages was enabled: only
  # main may deploy to it (imported into the state).
  environments = {
    "github-pages" = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_herdquay" {
  source = "../../modules/github-repo-stack"

  repo_name   = "herdquay"
  description = "Persistent, remotely accessible AI coding environment for the homelab: Herdr, Claude Code, opencode and SSH in one unprivileged Docker image."
  topics      = ["docker", "claude-code", "opencode", "herdr", "ssh", "homelab", "dev-environment"]
  template    = local.default_template

  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's publishing jobs run in this environment. The release is dispatched by hand with
  # no reviewers, so its one rule is that only main may deploy to it: the workflow's guard job is
  # the first line, this the one a changed workflow on another branch cannot remove.
  environments = {
    release = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_homebrew_tap" {
  source = "../../modules/github-repo-stack"

  repo_name   = "homebrew-tap"
  description = "Homebrew tap for my projects."
  topics      = ["homebrew", "homebrew-tap", "homebrew-cask", "macos", "packaging"]

  # Shared tap, one per account rather than one per project: every project that
  # ships to Homebrew adds its own file here (Casks/<name>.rb, Formula/<name>.rb),
  # and `brew install leinardi/tap/<name>` resolves any of them. monmux is the
  # first; adding another needs no change in this stack.
  #
  # Nothing here is written by hand: each project's release pipeline pushes its
  # updated cask straight to the default branch with a token. The default-branch
  # ruleset requires a pull request with an approving review, and the only bypass
  # actor is admin with bypass_mode = "pull_request", which bypasses via a PR
  # rather than around it -- so leaving the ruleset on would fail every release at
  # the moment it publishes.
  default_branch_ruleset_enabled = false

  # The review by ai-code-review, see local.ai_review. Without a ruleset nothing requires its check.
  pull_request_target_workflows = local.ai_review.workflows

  # Packaging bugs belong on the repository that produces the cask or formula, not
  # on the tap that only carries the generated file.
  has_issues = false

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_homelab" {
  source = "../../modules/github-repo-stack"

  repo_name  = "homelab"
  visibility = "private"

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_jdinstaller" {
  source = "../../modules/github-repo-stack"

  repo_name   = "JDInstaller"
  description = "An Ansible playbook to automate the setup of a personalized Ubuntu"
  topics      = ["ansible", "ansible-playbook", "ansible-role", "automation", "ubuntu", "davinci-resolve"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.master_checks
  pull_request_target_workflows      = local.ai_review.workflows

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_jdinstaller_macos" {
  source = "../../modules/github-repo-stack"

  repo_name   = "JDInstaller-macOS"
  description = "An Ansible playbook to automate the setup of macOS personalizations."
  topics      = ["ansible", "macos", "automation"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.master_checks
  pull_request_target_workflows      = local.ai_review.workflows

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_kotlin_awtrix_light" {
  source = "../../modules/github-repo-stack"

  repo_name = "kotlin-awtrix-light"

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_make_common" {
  source = "../../modules/github-repo-stack"

  repo_name   = "make-common"
  description = "Shared Makefile snippets and reusable tasks."
  topics      = ["makefile", "automation", "tooling"]
  template    = local.default_template

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded, so it is the only check of CI to require. CI runs on every pull request and push to the
  # default branch with no path filter, so it always reports.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_monmux" {
  source = "../../modules/github-repo-stack"

  repo_name   = "monmux"
  description = "Fail-closed CLI that switches supported monitors between video inputs on Linux and macOS: it writes only when the attached monitor is identified in a built-in catalog and the requested input is verified for that model."
  topics = [
    "monitor",
    "monitor-control",
    "input-switching",
    "ddc",
    "ddc-ci",
    "ddcutil",
    "m1ddc",
    "cli",
    "go",
    "linux",
    "macos",
  ]

  label_overrides = {
    "catalog" = {
      description = "Supported-monitor catalog: entries, evidence, enabling"
      color       = "#5319E7"
    }
  }

  actions_variables = {
    CLOUDSMITH_SERVICE_SLUG = "github-actions-release-0awa"
  }

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded, so it is the only check of CI to require. CI runs on every pull request and push to the
  # default branch with no path filter, so it always reports.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's publishing jobs run in this environment. The release is dispatched by hand with
  # no reviewers, so its one rule is that only main may deploy to it: the workflow's guard job is
  # the first line, this the one a changed workflow on another branch cannot remove.
  environments = {
    release = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_podokes" {
  source = "../../modules/github-repo-stack"

  repo_name   = "podokes"
  description = "Find out how fast your drive really is, and whether you can trust the number."
  topics      = ["benchmark", "disk-benchmark", "storage", "ssd", "fio", "linux", "gtk", "libadwaita", "rust", "flatpak"]

  homepage_url = "https://leinardi.github.io/podokes/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  # Created empty: the existing local history was pushed to it, and brought its GPL-3.0-or-later
  # license.
  auto_init        = false
  license_template = null

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job, is `if: always()` and fails
  # unless each succeeded, so it is the only check of ci.yaml to require. ci.yaml runs on every pull
  # request and on workflow_dispatch, so the release bump pull request (opened with GITHUB_TOKEN, CI
  # dispatched on its branch) gets it too. The pull request that brings these triggers is the first
  # one after the repository is public, and runs them itself.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's version-bump-pr opens the bump pull request with GITHUB_TOKEN. No environment:
  # the release holds no secret (podokes docs/internal/release.md).
  actions_can_create_pull_requests = true

  # docs.yaml's deploy job runs in github-pages, which GitHub created on the first deploy attempt:
  # only main may deploy to it (imported into the state).
  environments = {
    "github-pages" = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_pointerparity" {
  source = "../../modules/github-repo-stack"

  repo_name  = "pointerparity"
  visibility = "private"

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_repo_docs_toolkit" {
  source = "../../modules/github-repo-stack"

  repo_name   = "repo-docs-toolkit"
  description = "Agent skills for repository documentation that stays true to the code: write, audit and restructure docs, publish them as a Zensical site, and write lean READMEs."
  topics      = ["documentation", "docs", "readme", "zensical", "mkdocs", "github-pages", "claude-code", "claude-code-plugin", "agent-skills"]

  homepage_url = "https://leinardi.github.io/repo-docs-toolkit/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  # Created empty: the existing local tree (with its own LICENSE) is pushed as the first commit.
  auto_init        = false
  license_template = null

  # ci-result (.github/workflows/ci.yaml) runs on pull_request, push and workflow_dispatch with
  # `if: always()`, so it reports on every run, including the dispatch release.yaml fires at its
  # GITHUB_TOKEN-authored bump PR. The reviewdog jobs are pull_request-only and must not be required.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml opens its version-bump pull request with GITHUB_TOKEN.
  actions_can_create_pull_requests = true

  # docs.yaml's deploy job runs in github-pages, which GitHub created when Pages was enabled: only
  # main may deploy to it (imported into the state).
  environments = {
    "github-pages" = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_rust_common" {
  source = "../../modules/github-repo-stack"

  repo_name   = "rust-common"
  description = "Shared Rust crates for the leinardi projects: Go-compatible helpers, Prometheus text exposition, HTTP server plumbing, test environment helpers and repository meta checks."
  topics      = ["rust", "cargo-workspace", "shared-library", "homelab"]
  template    = local.default_template

  # ci-result (.github/workflows/ci.yaml) runs on pull_request, push and workflow_dispatch with
  # `if: always()` and needs pre-commit-all, conventional-commits, rust and feature-matrix, so it
  # reports on every run. The lint jobs that only run on pull requests are not required.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml opens its version-bump pull request with GITHUB_TOKEN.
  actions_can_create_pull_requests = true

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_snapmaker_u1" {
  source = "../../modules/github-repo-stack"

  repo_name  = "snapmaker-u1"
  topics     = ["snapmaker", "u1", "3d-printing"]
  visibility = "private"
  template   = local.default_template

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_swarm_device_access" {
  source = "../../modules/github-repo-stack"

  repo_name   = "swarm-device-access"
  description = "Give Docker Swarm services access to the GPUs, USB devices and other hardware on your nodes, with a bind mount and a label."
  topics      = ["docker-swarm", "device-passthrough", "cgroups", "ebpf"]

  homepage_url = "https://leinardi.github.io/swarm-device-access/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded, so it is the only check of CI to require. CI runs on every pull request and push to the
  # default branch with no path filter, so it always reports.
  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.master_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's publishing jobs run in this environment. The release is dispatched by hand with
  # no reviewers, so its one rule is that only master may deploy to it: the workflow's guard job is
  # the first line, this the one a changed workflow on another branch cannot remove. docs.yaml's
  # deploy job runs in github-pages, which GitHub created when Pages was enabled: only master may
  # deploy to it either (imported into the state).
  environments = {
    release        = { deployment_branches = ["master"] }
    "github-pages" = { deployment_branches = ["master"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_swarm_rootless_docker" {
  source = "../../modules/github-repo-stack"

  repo_name   = "swarm-rootless-docker"
  description = "Dedicated rootless Docker daemon per Docker Swarm service: an unprivileged launcher creates and supervises a rootless dockerd container next to its consumer, without ever exposing the host's Docker daemon."
  topics      = ["docker-swarm", "rootless-docker", "docker-in-docker", "rust", "homelab"]
  template    = local.default_template

  default_branch_required_checks = ["ci-result"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.main_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's release job pushes the tag and the images with the
  # environment's secrets. The release is unattended (daily schedule, no
  # reviewers), so the environment's one rule is that only main may deploy to
  # it: the workflow's own guard job is the first line, this the one a changed
  # workflow on another branch cannot remove.
  environments = {
    release = { deployment_branches = ["main"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}

module "repo_swarm_scheduler_exporter" {
  source = "../../modules/github-repo-stack"

  repo_name   = "swarm-scheduler-exporter"
  description = "Prometheus exporter for Docker Swarm focused on task state visibility, accurate desired replicas, and operability at scale."
  topics      = ["prometheus", "docker-swarm", "exporter", "monitoring"]

  homepage_url = "https://leinardi.github.io/swarm-scheduler-exporter/"

  # The docs site: .github/workflows/docs.yaml builds it with Zensical and deploys it with
  # actions/deploy-pages, so Pages publishes from GitHub Actions. The URL matches site_url in
  # zensical.toml.
  pages = {}

  # ci-result (.github/workflows/ci.yaml) needs every other ci.yaml job and fails unless each
  # succeeded; integration (.github/workflows/integration.yaml) runs the Swarm suite, which the
  # release also gates on. Both workflows run on every pull request and push to master with no path
  # filter, so both always report.
  default_branch_required_checks = ["ci-result", "integration"]

  # The review by ai-code-review, see local.ai_review.
  default_branch_required_app_checks = local.ai_review.master_checks
  pull_request_target_workflows      = local.ai_review.workflows

  # release.yaml's publishing jobs run in this environment. The release is dispatched by hand with
  # no reviewers, so its one rule is that only master may deploy to it: the workflow's guard job is
  # the first line, this the one a changed workflow on another branch cannot remove. docs.yaml's
  # deploy job runs in github-pages, which GitHub created when Pages was enabled: only master may
  # deploy to it either (imported into the state).
  environments = {
    release        = { deployment_branches = ["master"] }
    "github-pages" = { deployment_branches = ["master"] }
  }

  enable_rulesets_on_private = var.enable_rulesets_on_private
}
