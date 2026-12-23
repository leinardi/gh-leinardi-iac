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

# Each repository as GitHub has it now. security_and_analysis below needs the live visibility: the
# provider sends security_and_analysis in its first repository update and the visibility change in
# a later one, so in an apply that makes a repository public, GitHub would get the secret scanning
# settings while the repository is still private, and reject them. A repository that does not
# exist yet reads as an empty visibility rather than an error. Only the repositories that can get
# the block are read: public and unarchived in the configuration.
data "github_repository" "current" {
  for_each = {
    for key, repo in var.repos : key => repo
    if repo.visibility == "public" && !coalesce(repo.archived, false)
  }

  name = each.value.name
}

resource "github_repository" "this" {
  for_each = var.repos

  allow_auto_merge       = coalesce(try(each.value.allow_auto_merge, null), each.value.visibility == "public")
  allow_merge_commit     = try(each.value.allow_merge_commit, true)
  allow_rebase_merge     = try(each.value.allow_rebase_merge, true)
  allow_squash_merge     = try(each.value.allow_squash_merge, true)
  allow_update_branch    = try(each.value.allow_update_branch, true)
  archive_on_destroy     = try(each.value.archive_on_destroy, true)
  archived               = try(each.value.archived, false)
  auto_init              = try(each.value.auto_init, false)
  delete_branch_on_merge = try(each.value.delete_branch_on_merge, true)
  description            = try(each.value.description, null)
  has_issues             = try(each.value.has_issues, true)
  has_projects           = try(each.value.has_projects, false)
  has_wiki               = try(each.value.has_wiki, false)
  homepage_url           = try(each.value.homepage_url, null)
  is_template            = try(each.value.is_template, false)
  license_template       = try(each.value.license_template, null)
  name                   = each.value.name
  topics                 = try(each.value.topics, [])
  visibility             = each.value.visibility

  # Default: enable alerts, but they must be false if the repo is archived
  vulnerability_alerts = try(
    each.value.vulnerability_alerts,
    try(each.value.archived, false) ? false : true,
  )

  # Optional template repository used at creation time
  dynamic "template" {
    # if "template" is missing, we don't create the block
    for_each = try(each.value.template, null) == null ? [] : [each.value.template]

    content {
      owner                = template.value.owner
      repository           = template.value.repository
      include_all_branches = try(template.value.include_all_branches, false)
    }
  }

  # Optional GitHub Pages site
  dynamic "pages" {
    for_each = try(each.value.pages, null) == null ? [] : [each.value.pages]

    content {
      build_type = pages.value.build_type
      cname      = pages.value.cname

      dynamic "source" {
        for_each = pages.value.source == null ? [] : [pages.value.source]

        content {
          branch = source.value.branch
          path   = source.value.path
        }
      }
    }
  }

  # Secret scanning and its push protection on every public, unarchived repository. GitHub turns
  # both on only for a repository created public, so one made public later keeps them off until
  # they are set. A private repository rejects them without Advanced Security, and an archived one
  # is read-only. Leaving the block out leaves the settings unmanaged rather than turning them off.
  # The block also waits until the repository is public on GitHub (data.github_repository.current,
  # read only for a public, unarchived configuration): the apply that makes a repository public, or
  # creates one, leaves it out, and the next adds it.
  dynamic "security_and_analysis" {
    for_each = try(data.github_repository.current[each.key].visibility, null) == "public" ? [1] : []

    content {
      secret_scanning {
        status = "enabled"
      }
      secret_scanning_push_protection {
        status = "enabled"
      }
    }
  }

  lifecycle {
    ignore_changes = [template]
  }
}
