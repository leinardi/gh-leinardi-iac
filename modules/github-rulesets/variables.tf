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

variable "repository" {
  type        = string
  description = "Repository name"
}

variable "enabled" {
  type        = bool
  default     = true
  description = "If false, no rulesets are created."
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
  description = <<EOT
Approving reviews a pull request to the default branch needs. With 0, nobody has to approve the last
push either, so a required check is what gates a pull request of the code owner. The code owner still
has to approve everybody else's, bots included.
EOT

  validation {
    condition     = contains(range(0, 11), var.default_branch_required_approvals)
    error_message = "default_branch_required_approvals must be a whole number from 0 to 10."
  }
}

variable "default_branch_required_app_checks" {
  type        = map(number)
  default     = {}
  description = <<EOT
Checks the default branch requires from one GitHub App only, keyed by check name, with the App's ID
(not its client ID) as value. For a check that any workflow could otherwise report under the same name.
EOT

  validation {
    condition     = length(setintersection(keys(var.default_branch_required_app_checks), var.default_branch_required_checks)) == 0
    error_message = "A check is either in default_branch_required_checks or in default_branch_required_app_checks."
  }
}

variable "extra_protected_branches" {
  type = map(object({
    required_checks = optional(list(string), [])
  }))
  default     = {}
  description = <<EOT
Branches other than the default branch that get the same protection (pull request with review, no
deletion or force-push), keyed by branch name, each with its own required checks. For a trunk that
is not yet the default branch; the default branch's ruleset is unchanged.
EOT

  validation {
    condition = alltrue([
      for name in keys(var.extra_protected_branches) :
      can(regex("^[A-Za-z0-9._/-]+$", name)) && !strcontains(name, "..")
    ])
    error_message = "extra_protected_branches keys must be plain branch names (no patterns, no refs/heads/ prefix)."
  }
}

variable "bypass_actors" {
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
