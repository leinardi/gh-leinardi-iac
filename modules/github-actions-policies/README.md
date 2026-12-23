# github-actions-policies

<!-- markdownlint-disable MD034 MD060 table-format -->
<!-- BEGINNING OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [terraform_data.cleanup](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [terraform_data.policy](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allowed_events"></a> [allowed\_events](#input\_allowed\_events) | The events that may start these workflows. | `list(string)` | <pre>[<br/>  "pull_request",<br/>  "pull_request_target",<br/>  "issue_comment"<br/>]</pre> | no |
| <a name="input_full_name"></a> [full\_name](#input\_full\_name) | GitHub repository with its owner, e.g. "leinardi/gh-leinardi-iac" | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the policy. It is how the policy is found again, so a policy made by hand with this name is taken over. | `string` | `"Allow pull_request_target for the review workflows"` | no |
| <a name="input_workflow_paths"></a> [workflow\_paths](#input\_workflow\_paths) | The workflow files the policy covers, e.g. ".github/workflows/ai-review.yaml". Every other workflow keeps GitHub's default. | `list(string)` | n/a | yes |

## Outputs

No outputs.
<!-- END OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
<!-- markdownlint-enable MD034 MD060 table-format -->
