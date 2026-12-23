# MIT License
#
# Copyright (c) 2026 Roberto Leinardi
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


variable "repo_name" {
  type        = string
  description = "Repository name"
}

variable "description" {
  type    = string
  default = null
}

variable "homepage_url" {
  type        = string
  default     = null
  description = "Website shown in the repository's About box. null leaves it unmanaged."
}

variable "topics" {
  type        = list(string)
  default     = []
  description = "Extra topics. 'gh-leinardi-iac' is always added."
}

variable "visibility" {
  type        = string
  default     = "public"
  description = "public or private"
}

# Optional template used only at creation time.
# If null, repo is created without template (or imported).
variable "template" {
  type = object({
    owner                = string
    repository           = string
    include_all_branches = optional(bool)
  })
  default = null
}

variable "pages" {
  type = object({
    build_type = optional(string, "workflow")
    cname      = optional(string)
    source = optional(object({
      branch = string
      path   = optional(string)
    }))
  })
  default     = null
  description = <<EOT
GitHub Pages site (Settings -> Pages). build_type "workflow" (the default)
publishes what a GitHub Actions workflow deploys with actions/deploy-pages;
"legacy" publishes the branch given in source. null leaves Pages unmanaged.

    pages = {}
EOT
}

variable "labels_authoritative" {
  type    = bool
  default = true
}

variable "default_labels" {
  type = map(object({
    color       = string
    description = optional(string)
  }))
  default = {
    # === Type labels ===
    "bug" = {
      description = "Unexpected problem / unintended behavior"
      color       = "#D73A4A"
    }
    "regression" = {
      description = "Something that used to work now breaks"
      color       = "#B60205"
    }
    "feature" = {
      description = "New user-visible capability"
      color       = "#2CBE4E"
    }
    "enhancement" = {
      description = "Improvement to existing behavior / UX"
      color       = "#0E8A16"
    }
    "documentation" = {
      description = "Docs updates, examples, comments"
      color       = "#0075CA"
    }
    "chore" = {
      description = "Internal maintenance (repo hygiene, misc scripts)"
      color       = "#E4E669"
    }
    "refactor" = {
      description = "Code restructuring without behavior change"
      color       = "#BFDADC"
    }
    "performance" = {
      description = "Perf/latency/memory improvements"
      color       = "#F9D0C4"
    }
    "security" = {
      description = "Security issue or fix (public, non-sensitive)"
      color       = "#86181D"
    }
    "dependencies" = {
      description = "Dependency bumps, lockfile changes, dependency fixes"
      color       = "#1D76DB"
    }
    "test" = {
      description = "Adding/fixing tests"
      color       = "#FBCA04"
    }
    "ci" = {
      description = "CI/CD, build, release pipelines"
      color       = "#E4E669"
    }
    "ux/ui" = {
      description = "Visual or interaction design changes"
      color       = "#C5A5FF"
    }

    # === Status / workflow ===
    "status: needs triage" = {
      description = "New, not yet looked at by a maintainer"
      color       = "#D4C5F9"
    }
    "status: needs info" = {
      description = "Awaiting reporter clarification / repro steps"
      color       = "#FFEA7F"
    }
    "status: accepted" = {
      description = "Agreed it’s valid and we intend to address it"
      color       = "#0E8A16"
    }
    "status: in progress" = {
      description = "Someone is actively working on it"
      color       = "#BFDADC"
    }
    "status: blocked" = {
      description = "Blocked by another issue/PR or external dependency"
      color       = "#E99695"
    }
    "status: ready for review" = {
      description = "PR is ready for maintainer review"
      color       = "#0075CA"
    }
    "status: needs changes" = {
      description = "Review left requested changes"
      color       = "#D93F0B"
    }
    "status: ready to merge" = {
      description = "Approved, CI green, waiting to be merged"
      color       = "#0E8A16"
    }
    "status: duplicate" = {
      description = "Duplicate of another issue"
      color       = "#E4E7EB"
    }
    "status: wontfix" = {
      description = "Valid but not something we’ll address"
      color       = "#E4E7EB"
    }
    "status: invalid" = {
      description = "Not a bug / not actionable / out of scope"
      color       = "#E4E7EB"
    }
    "status: on hold" = {
      description = "Paused indefinitely but not explicitly wontfix"
      color       = "#E4E7EB"
    }

    # === Priority ===
    "priority: critical" = {
      description = "Outage, data loss, or severe regression"
      color       = "#B60205"
    }
    "priority: high" = {
      description = "Needs to be addressed soon"
      color       = "#D73A4A"
    }
    "priority: medium" = {
      description = "Normal work"
      color       = "#FBCA04"
    }
    "priority: low" = {
      description = "Nice to have / low impact"
      color       = "#C2E0C6"
    }

    # === Contributor & docs ===
    "good first issue" = {
      description = "Small, well-scoped, with guidance for newcomers"
      color       = "#7057FF"
    }
    "help wanted" = {
      description = "Maintainers explicitly invite contributions"
      color       = "#008672"
    }
    "docs-needed" = {
      description = "Docs must be updated/added before this is done"
      color       = "#1D76DB"
    }
    "tests-needed" = {
      description = "Tests missing or insufficient"
      color       = "#FBCA04"
    }
    "breaking change" = {
      description = "Introduces a breaking change; needs major release / notes"
      color       = "#D93F0B"
    }
    "design-needed" = {
      description = "Needs UX or visual design input"
      color       = "#C5A5FF"
    }

    # === Meta / communication ===
    "question" = {
      description = "Support / “how do I do X?” / usage questions"
      color       = "#D876E3"
    }
    "discussion" = {
      description = "Open-ended design or architecture discussion"
      color       = "#E99695"
    }
    "needs decision" = {
      description = "Awaiting a maintainer / steering decision"
      color       = "#D876E3"
    }
    "roadmap" = {
      description = "Part of a planned roadmap or milestone theme"
      color       = "#0E8A16"
    }
  }
}

variable "label_overrides" {
  type = map(object({
    color       = string
    description = optional(string)
  }))
  default     = {}
  description = "Per-repo label overrides/additions"
}

variable "actions_variables" {
  type        = map(string)
  default     = {}
  description = <<EOT
Repository-level GitHub Actions variables (name -> value).

Names are normalized to uppercase. Multiline values are supported via HCL
heredoc. Never put secrets here: this configuration is public.
EOT
}

variable "actions_can_create_pull_requests" {
  type        = bool
  default     = null
  description = <<EOT
Whether GitHub Actions may create and approve pull requests (Settings -> Actions
-> General -> Workflow permissions). Setting it also manages the GITHUB_TOKEN
default permission, kept at read. null leaves both settings unmanaged.
EOT
}

variable "environments" {
  type = map(object({
    deployment_branches = optional(list(string), [])
    deployment_tags     = optional(list(string), [])
    protected_branches  = optional(bool, false)
    reviewer_users      = optional(list(number), [])
    reviewer_teams      = optional(list(number), [])
    prevent_self_review = optional(bool, false)
    wait_timer          = optional(number, 0)
    can_admins_bypass   = optional(bool, false)
  }))
  default     = {}
  description = <<EOT
Deployment environments (name -> settings), passed to github-environments,
whose README documents each setting. An environment a workflow job names is
created by GitHub on first use with no rules; declaring it here gives it its
rules, e.g. a release environment only main may deploy to:

    environments = {
      release = { deployment_branches = ["main"] }
    }
EOT
}

# Repo defaults
variable "allow_auto_merge" {
  # Keep parity with your github-repositories module default:
  # if null, module decides based on visibility (public => true).
  type    = bool
  default = null
}

variable "allow_merge_commit" {
  type    = bool
  default = true
}

variable "allow_rebase_merge" {
  type    = bool
  default = false
}

variable "allow_squash_merge" {
  type    = bool
  default = false
}

variable "allow_update_branch" {
  type    = bool
  default = true
}

variable "archive_on_destroy" {
  type    = bool
  default = true
}

variable "auto_init" {
  type    = bool
  default = true
}

variable "delete_branch_on_merge" {
  type    = bool
  default = true
}

variable "has_issues" {
  type    = bool
  default = true
}

variable "has_projects" {
  type    = bool
  default = false
}

variable "has_wiki" {
  type    = bool
  default = false
}

variable "license_template" {
  type    = string
  default = "mit"
}

variable "vulnerability_alerts" {
  type    = bool
  default = true
}

variable "private_vulnerability_reporting" {
  type        = bool
  default     = null
  description = <<EOT
Whether people can report a security vulnerability privately (Security -> Advisories -> Report a
vulnerability), the channel SECURITY.md points to. null turns it on for a public repository and
leaves a private one unmanaged (GitHub offers it on public repositories only).
EOT
}

# Rulesets knobs
variable "enable_rulesets_on_private" {
  type        = bool
  default     = false
  description = "If false, rulesets only for public repos (GitHub Free limitation)."
}

variable "default_branch_ruleset_enabled" {
  type    = bool
  default = true
}

variable "immutable_tags_ruleset_enabled" {
  type    = bool
  default = true
}

variable "default_branch_required_checks" {
  type    = list(string)
  default = []
}

variable "default_branch_required_approvals" {
  type        = number
  default     = 1
  description = "Approving reviews a pull request to the default branch needs, 0 to rely on its checks (see the github-rulesets module)."
}

variable "default_branch_required_app_checks" {
  type        = map(number)
  default     = {}
  description = "Checks the default branch requires from one GitHub App only: check name to App ID (see the github-rulesets module)."
}

variable "extra_protected_branches" {
  type = map(object({
    required_checks = optional(list(string), [])
  }))
  default     = {}
  description = "Branches besides the default branch protected like it, each with its own required checks (see the github-rulesets module)."
}

variable "default_branch_bypass_actors" {
  type = list(object({
    actor_id    = number
    actor_type  = string
    bypass_mode = string
  }))
  default = [
    {
      actor_id    = 5
      actor_type  = "RepositoryRole"
      bypass_mode = "pull_request"
    }
  ]
}

variable "pull_request_target_workflows" {
  type        = list(string)
  default     = []
  description = <<EOT
Workflow files that may run on pull_request_target and issue_comment, such as the caller of
leinardi/ai-code-review. A public repository needs an Actions policy for that; on a private one
nothing is managed. The policy allows these files pull_request, pull_request_target and
issue_comment, and no other event.

Such a workflow runs with the repository's secrets on pull requests from anyone, so list only files
that never check out or run what the pull request contains.
EOT
}
