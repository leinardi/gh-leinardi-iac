# github-rulesets

<!-- markdownlint-disable MD034 MD060 table-format -->
<!-- BEGINNING OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.1 |
| <a name="requirement_github"></a> [github](#requirement\_github) | ~> 6.6 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_github"></a> [github](#provider\_github) | 6.11.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [github_repository_ruleset.default_branch_protection](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/repository_ruleset) | resource |
| [github_repository_ruleset.extra_branch_protection](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/repository_ruleset) | resource |
| [github_repository_ruleset.immutable_tags](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/repository_ruleset) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bypass_actors"></a> [bypass\_actors](#input\_bypass\_actors) | n/a | <pre>list(object({<br/>    actor_id    = number<br/>    actor_type  = string<br/>    bypass_mode = string<br/>  }))</pre> | <pre>[<br/>  {<br/>    "actor_id": 5,<br/>    "actor_type": "RepositoryRole",<br/>    "bypass_mode": "pull_request"<br/>  }<br/>]</pre> | no |
| <a name="input_default_branch_required_app_checks"></a> [default\_branch\_required\_app\_checks](#input\_default\_branch\_required\_app\_checks) | Checks the default branch requires from one GitHub App only, keyed by check name, with the App's ID<br/>(not its client ID) as value. For a check that any workflow could otherwise report under the same name. | `map(number)` | `{}` | no |
| <a name="input_default_branch_required_approvals"></a> [default\_branch\_required\_approvals](#input\_default\_branch\_required\_approvals) | Approving reviews a pull request to the default branch needs. With 0, nobody has to approve the last<br/>push either, so a required check is what gates a pull request of the code owner. The code owner still<br/>has to approve everybody else's, bots included. | `number` | `1` | no |
| <a name="input_default_branch_required_checks"></a> [default\_branch\_required\_checks](#input\_default\_branch\_required\_checks) | n/a | `list(string)` | `[]` | no |
| <a name="input_default_branch_ruleset_enabled"></a> [default\_branch\_ruleset\_enabled](#input\_default\_branch\_ruleset\_enabled) | n/a | `bool` | `true` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | If false, no rulesets are created. | `bool` | `true` | no |
| <a name="input_extra_protected_branches"></a> [extra\_protected\_branches](#input\_extra\_protected\_branches) | Branches other than the default branch that get the same protection (pull request with review, no<br/>deletion or force-push), keyed by branch name, each with its own required checks. For a trunk that<br/>is not yet the default branch; the default branch's ruleset is unchanged. | <pre>map(object({<br/>    required_checks = optional(list(string), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_immutable_tags_ruleset_enabled"></a> [immutable\_tags\_ruleset\_enabled](#input\_immutable\_tags\_ruleset\_enabled) | n/a | `bool` | `true` | no |
| <a name="input_repository"></a> [repository](#input\_repository) | Repository name | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
<!-- markdownlint-enable MD034 MD060 table-format -->
