<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
| ---- | ------- |
| terraform | >= 1.5.0 |
| google | >= 4.58.0 |
| local | >= 2.4.0 |
| random | >= 2.1 |

### Providers

| Name | Version |
| ---- | ------- |
| random | >= 2.1 |
| google | >= 4.58.0 |
| local | >= 2.4.0 |

### Modules

No modules.

### Resources

| Name | Type |
| ---- | ---- |
| [google_service_account.cxm](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/service_account) | resource |
| [google_service_account_key.cxm](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/service_account_key) | resource |
| [local_sensitive_file.private_key](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/sensitive_file) | resource |
| [random_id.uniq](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [google_project.selected](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/project) | data source |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| service_account_name | The service account name. | `string` | `""` | no |
| project_id | A project ID different from the default defined inside the provider | `string` | `""` | no |
| dry_run | Setting dry_run to true will prevent the module from creating new resources. | `bool` | `false` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| created | True if the service account was created successfully. |
| name | The Service Account name. |
| email | The Service Account email. |
| project_id | The Project ID. |
| private_key | The private key in JSON format, base64 encoded. |
<!-- END_TF_DOCS -->
