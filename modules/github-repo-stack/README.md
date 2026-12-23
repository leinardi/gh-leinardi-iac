# github-repo-stack

<!-- markdownlint-disable MD034 MD060 table-format -->
<!-- BEGINNING OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.1 |
| <a name="requirement_github"></a> [github](#requirement\_github) | ~> 6.6 |
| <a name="requirement_time"></a> [time](#requirement\_time) | ~> 0.14 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_github"></a> [github](#provider\_github) | 6.11.1 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |
| <a name="provider_time"></a> [time](#provider\_time) | 0.14.2 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_actions_policies"></a> [actions\_policies](#module\_actions\_policies) | ../github-actions-policies | n/a |
| <a name="module_actions_variables"></a> [actions\_variables](#module\_actions\_variables) | ../github-actions-variables | n/a |
| <a name="module_environments"></a> [environments](#module\_environments) | ../github-environments | n/a |
| <a name="module_labels"></a> [labels](#module\_labels) | ../github-labels | n/a |
| <a name="module_repo"></a> [repo](#module\_repo) | ../github-repositories | n/a |
| <a name="module_rulesets"></a> [rulesets](#module\_rulesets) | ../github-rulesets | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [github_workflow_repository_permissions.this](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/workflow_repository_permissions) | resource |
| [terraform_data.private_vulnerability_reporting](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [time_sleep.after_repo_create](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_actions_can_create_pull_requests"></a> [actions\_can\_create\_pull\_requests](#input\_actions\_can\_create\_pull\_requests) | Whether GitHub Actions may create and approve pull requests (Settings -> Actions<br/>-> General -> Workflow permissions). Setting it also manages the GITHUB\_TOKEN<br/>default permission, kept at read. null leaves both settings unmanaged. | `bool` | `null` | no |
| <a name="input_actions_variables"></a> [actions\_variables](#input\_actions\_variables) | Repository-level GitHub Actions variables (name -> value).<br/><br/>Names are normalized to uppercase. Multiline values are supported via HCL<br/>heredoc. Never put secrets here: this configuration is public. | `map(string)` | `{}` | no |
| <a name="input_allow_auto_merge"></a> [allow\_auto\_merge](#input\_allow\_auto\_merge) | Repo defaults | `bool` | `null` | no |
| <a name="input_allow_merge_commit"></a> [allow\_merge\_commit](#input\_allow\_merge\_commit) | n/a | `bool` | `true` | no |
| <a name="input_allow_rebase_merge"></a> [allow\_rebase\_merge](#input\_allow\_rebase\_merge) | n/a | `bool` | `false` | no |
| <a name="input_allow_squash_merge"></a> [allow\_squash\_merge](#input\_allow\_squash\_merge) | n/a | `bool` | `false` | no |
| <a name="input_allow_update_branch"></a> [allow\_update\_branch](#input\_allow\_update\_branch) | n/a | `bool` | `true` | no |
| <a name="input_archive_on_destroy"></a> [archive\_on\_destroy](#input\_archive\_on\_destroy) | n/a | `bool` | `true` | no |
| <a name="input_auto_init"></a> [auto\_init](#input\_auto\_init) | n/a | `bool` | `true` | no |
| <a name="input_default_branch_bypass_actors"></a> [default\_branch\_bypass\_actors](#input\_default\_branch\_bypass\_actors) | n/a | <pre>list(object({<br/>    actor_id    = number<br/>    actor_type  = string<br/>    bypass_mode = string<br/>  }))</pre> | <pre>[<br/>  {<br/>    "actor_id": 5,<br/>    "actor_type": "RepositoryRole",<br/>    "bypass_mode": "pull_request"<br/>  }<br/>]</pre> | no |
| <a name="input_default_branch_required_app_checks"></a> [default\_branch\_required\_app\_checks](#input\_default\_branch\_required\_app\_checks) | Checks the default branch requires from one GitHub App only: check name to App ID (see the github-rulesets module). | `map(number)` | `{}` | no |
| <a name="input_default_branch_required_approvals"></a> [default\_branch\_required\_approvals](#input\_default\_branch\_required\_approvals) | Approving reviews a pull request to the default branch needs, 0 to rely on its checks (see the github-rulesets module). | `number` | `1` | no |
| <a name="input_default_branch_required_checks"></a> [default\_branch\_required\_checks](#input\_default\_branch\_required\_checks) | n/a | `list(string)` | `[]` | no |
| <a name="input_default_branch_ruleset_enabled"></a> [default\_branch\_ruleset\_enabled](#input\_default\_branch\_ruleset\_enabled) | n/a | `bool` | `true` | no |
| <a name="input_default_labels"></a> [default\_labels](#input\_default\_labels) | n/a | <pre>map(object({<br/>    color       = string<br/>    description = optional(string)<br/>  }))</pre> | <pre>{<br/>  "breaking change": {<br/>    "color": "#D93F0B",<br/>    "description": "Introduces a breaking change; needs major release / notes"<br/>  },<br/>  "bug": {<br/>    "color": "#D73A4A",<br/>    "description": "Unexpected problem / unintended behavior"<br/>  },<br/>  "chore": {<br/>    "color": "#E4E669",<br/>    "description": "Internal maintenance (repo hygiene, misc scripts)"<br/>  },<br/>  "ci": {<br/>    "color": "#E4E669",<br/>    "description": "CI/CD, build, release pipelines"<br/>  },<br/>  "dependencies": {<br/>    "color": "#1D76DB",<br/>    "description": "Dependency bumps, lockfile changes, dependency fixes"<br/>  },<br/>  "design-needed": {<br/>    "color": "#C5A5FF",<br/>    "description": "Needs UX or visual design input"<br/>  },<br/>  "discussion": {<br/>    "color": "#E99695",<br/>    "description": "Open-ended design or architecture discussion"<br/>  },<br/>  "docs-needed": {<br/>    "color": "#1D76DB",<br/>    "description": "Docs must be updated/added before this is done"<br/>  },<br/>  "documentation": {<br/>    "color": "#0075CA",<br/>    "description": "Docs updates, examples, comments"<br/>  },<br/>  "enhancement": {<br/>    "color": "#0E8A16",<br/>    "description": "Improvement to existing behavior / UX"<br/>  },<br/>  "feature": {<br/>    "color": "#2CBE4E",<br/>    "description": "New user-visible capability"<br/>  },<br/>  "good first issue": {<br/>    "color": "#7057FF",<br/>    "description": "Small, well-scoped, with guidance for newcomers"<br/>  },<br/>  "help wanted": {<br/>    "color": "#008672",<br/>    "description": "Maintainers explicitly invite contributions"<br/>  },<br/>  "needs decision": {<br/>    "color": "#D876E3",<br/>    "description": "Awaiting a maintainer / steering decision"<br/>  },<br/>  "performance": {<br/>    "color": "#F9D0C4",<br/>    "description": "Perf/latency/memory improvements"<br/>  },<br/>  "priority: critical": {<br/>    "color": "#B60205",<br/>    "description": "Outage, data loss, or severe regression"<br/>  },<br/>  "priority: high": {<br/>    "color": "#D73A4A",<br/>    "description": "Needs to be addressed soon"<br/>  },<br/>  "priority: low": {<br/>    "color": "#C2E0C6",<br/>    "description": "Nice to have / low impact"<br/>  },<br/>  "priority: medium": {<br/>    "color": "#FBCA04",<br/>    "description": "Normal work"<br/>  },<br/>  "question": {<br/>    "color": "#D876E3",<br/>    "description": "Support / “how do I do X?” / usage questions"<br/>  },<br/>  "refactor": {<br/>    "color": "#BFDADC",<br/>    "description": "Code restructuring without behavior change"<br/>  },<br/>  "regression": {<br/>    "color": "#B60205",<br/>    "description": "Something that used to work now breaks"<br/>  },<br/>  "roadmap": {<br/>    "color": "#0E8A16",<br/>    "description": "Part of a planned roadmap or milestone theme"<br/>  },<br/>  "security": {<br/>    "color": "#86181D",<br/>    "description": "Security issue or fix (public, non-sensitive)"<br/>  },<br/>  "status: accepted": {<br/>    "color": "#0E8A16",<br/>    "description": "Agreed it’s valid and we intend to address it"<br/>  },<br/>  "status: blocked": {<br/>    "color": "#E99695",<br/>    "description": "Blocked by another issue/PR or external dependency"<br/>  },<br/>  "status: duplicate": {<br/>    "color": "#E4E7EB",<br/>    "description": "Duplicate of another issue"<br/>  },<br/>  "status: in progress": {<br/>    "color": "#BFDADC",<br/>    "description": "Someone is actively working on it"<br/>  },<br/>  "status: invalid": {<br/>    "color": "#E4E7EB",<br/>    "description": "Not a bug / not actionable / out of scope"<br/>  },<br/>  "status: needs changes": {<br/>    "color": "#D93F0B",<br/>    "description": "Review left requested changes"<br/>  },<br/>  "status: needs info": {<br/>    "color": "#FFEA7F",<br/>    "description": "Awaiting reporter clarification / repro steps"<br/>  },<br/>  "status: needs triage": {<br/>    "color": "#D4C5F9",<br/>    "description": "New, not yet looked at by a maintainer"<br/>  },<br/>  "status: on hold": {<br/>    "color": "#E4E7EB",<br/>    "description": "Paused indefinitely but not explicitly wontfix"<br/>  },<br/>  "status: ready for review": {<br/>    "color": "#0075CA",<br/>    "description": "PR is ready for maintainer review"<br/>  },<br/>  "status: ready to merge": {<br/>    "color": "#0E8A16",<br/>    "description": "Approved, CI green, waiting to be merged"<br/>  },<br/>  "status: wontfix": {<br/>    "color": "#E4E7EB",<br/>    "description": "Valid but not something we’ll address"<br/>  },<br/>  "test": {<br/>    "color": "#FBCA04",<br/>    "description": "Adding/fixing tests"<br/>  },<br/>  "tests-needed": {<br/>    "color": "#FBCA04",<br/>    "description": "Tests missing or insufficient"<br/>  },<br/>  "ux/ui": {<br/>    "color": "#C5A5FF",<br/>    "description": "Visual or interaction design changes"<br/>  }<br/>}</pre> | no |
| <a name="input_delete_branch_on_merge"></a> [delete\_branch\_on\_merge](#input\_delete\_branch\_on\_merge) | n/a | `bool` | `true` | no |
| <a name="input_description"></a> [description](#input\_description) | n/a | `string` | `null` | no |
| <a name="input_enable_rulesets_on_private"></a> [enable\_rulesets\_on\_private](#input\_enable\_rulesets\_on\_private) | If false, rulesets only for public repos (GitHub Free limitation). | `bool` | `false` | no |
| <a name="input_environments"></a> [environments](#input\_environments) | Deployment environments (name -> settings), passed to github-environments,<br/>whose README documents each setting. An environment a workflow job names is<br/>created by GitHub on first use with no rules; declaring it here gives it its<br/>rules, e.g. a release environment only main may deploy to:<br/><br/>    environments = {<br/>      release = { deployment\_branches = ["main"] }<br/>    } | <pre>map(object({<br/>    deployment_branches = optional(list(string), [])<br/>    deployment_tags     = optional(list(string), [])<br/>    protected_branches  = optional(bool, false)<br/>    reviewer_users      = optional(list(number), [])<br/>    reviewer_teams      = optional(list(number), [])<br/>    prevent_self_review = optional(bool, false)<br/>    wait_timer          = optional(number, 0)<br/>    can_admins_bypass   = optional(bool, false)<br/>  }))</pre> | `{}` | no |
| <a name="input_extra_protected_branches"></a> [extra\_protected\_branches](#input\_extra\_protected\_branches) | Branches besides the default branch protected like it, each with its own required checks (see the github-rulesets module). | <pre>map(object({<br/>    required_checks = optional(list(string), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_has_issues"></a> [has\_issues](#input\_has\_issues) | n/a | `bool` | `true` | no |
| <a name="input_has_projects"></a> [has\_projects](#input\_has\_projects) | n/a | `bool` | `false` | no |
| <a name="input_has_wiki"></a> [has\_wiki](#input\_has\_wiki) | n/a | `bool` | `false` | no |
| <a name="input_homepage_url"></a> [homepage\_url](#input\_homepage\_url) | Website shown in the repository's About box. null leaves it unmanaged. | `string` | `null` | no |
| <a name="input_immutable_tags_ruleset_enabled"></a> [immutable\_tags\_ruleset\_enabled](#input\_immutable\_tags\_ruleset\_enabled) | n/a | `bool` | `true` | no |
| <a name="input_label_overrides"></a> [label\_overrides](#input\_label\_overrides) | Per-repo label overrides/additions | <pre>map(object({<br/>    color       = string<br/>    description = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_labels_authoritative"></a> [labels\_authoritative](#input\_labels\_authoritative) | n/a | `bool` | `true` | no |
| <a name="input_license_template"></a> [license\_template](#input\_license\_template) | n/a | `string` | `"mit"` | no |
| <a name="input_pages"></a> [pages](#input\_pages) | GitHub Pages site (Settings -> Pages). build\_type "workflow" (the default)<br/>publishes what a GitHub Actions workflow deploys with actions/deploy-pages;<br/>"legacy" publishes the branch given in source. null leaves Pages unmanaged.<br/><br/>    pages = {} | <pre>object({<br/>    build_type = optional(string, "workflow")<br/>    cname      = optional(string)<br/>    source = optional(object({<br/>      branch = string<br/>      path   = optional(string)<br/>    }))<br/>  })</pre> | `null` | no |
| <a name="input_private_vulnerability_reporting"></a> [private\_vulnerability\_reporting](#input\_private\_vulnerability\_reporting) | Whether people can report a security vulnerability privately (Security -> Advisories -> Report a<br/>vulnerability), the channel SECURITY.md points to. null turns it on for a public repository and<br/>leaves a private one unmanaged (GitHub offers it on public repositories only). | `bool` | `null` | no |
| <a name="input_pull_request_target_workflows"></a> [pull\_request\_target\_workflows](#input\_pull\_request\_target\_workflows) | Workflow files that may run on pull\_request\_target and issue\_comment, such as the caller of<br/>leinardi/ai-code-review. A public repository needs an Actions policy for that; on a private one<br/>nothing is managed. The policy allows these files pull\_request, pull\_request\_target and<br/>issue\_comment, and no other event.<br/><br/>Such a workflow runs with the repository's secrets on pull requests from anyone, so list only files<br/>that never check out or run what the pull request contains. | `list(string)` | `[]` | no |
| <a name="input_repo_name"></a> [repo\_name](#input\_repo\_name) | Repository name | `string` | n/a | yes |
| <a name="input_template"></a> [template](#input\_template) | Optional template used only at creation time. If null, repo is created without template (or imported). | <pre>object({<br/>    owner                = string<br/>    repository           = string<br/>    include_all_branches = optional(bool)<br/>  })</pre> | `null` | no |
| <a name="input_topics"></a> [topics](#input\_topics) | Extra topics. 'gh-leinardi-iac' is always added. | `list(string)` | `[]` | no |
| <a name="input_visibility"></a> [visibility](#input\_visibility) | public or private | `string` | `"public"` | no |
| <a name="input_vulnerability_alerts"></a> [vulnerability\_alerts](#input\_vulnerability\_alerts) | n/a | `bool` | `true` | no |

## Outputs

No outputs.
<!-- END OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
<!-- markdownlint-enable MD034 MD060 table-format -->
