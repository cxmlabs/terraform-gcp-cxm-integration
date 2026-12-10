<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
| ---- | ------- |
| terraform | >= 1.1.0 |
| google | >= 4.58.0 |
| random | >= 2.1 |

### Providers

| Name | Version |
| ---- | ------- |
| random | >= 2.1 |
| google | >= 4.58.0 |

### Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| cxm_billing_svc_account | ../terraform-gcp-service-account | n/a |

### Resources

| Name | Type |
| ---- | ---- |
| [google_bigquery_dataset.detailed_billing_export_dataset](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/bigquery_dataset) | resource |
| [google_bigquery_dataset_iam_member.detailed_policies](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/bigquery_dataset_iam_member) | resource |
| [google_project_iam_member.for_cxm_service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_project_service.required_apis](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_service) | resource |
| [random_id.uniq](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [google_project.selected](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/project) | data source |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| required_apis | APIs that need to be enabled in GCP for Cloud ex Machina to operate. | `map(any)` | ```{ "bigquery": "bigquery.googleapis.com", "bigquerydatatransfer": "bigquerydatatransfer.googleapis.com", "iam": "iam.googleapis.com" }``` | no |
| project_id | A project ID different from the default defined inside the provider. | `string` | `""` | no |
| use_existing_service_account | Set this to true to use an existing Service Account. | `bool` | `false` | no |
| service_account_name | The Service Account name (required when use_existing_service_account is set to true). | `string` | `""` | no |
| service_account_private_key | The private key in JSON format, base64 encoded (required when use_existing_service_account is set to true). | `string` | `""` | no |
| prefix | The prefix that will be use at the beginning of every generated resource. | `string` | `"cxm-billing"` | no |
| labels | Set of labels which will be added to the resources managed by the module. | `map(string)` | `{}` | no |
| billing_dataset_location | Location used for BigQuery billing datasets. | `string` | n/a | yes |
| existing_detailed_dataset_id | The name of an existing dataset that contains detailed billing data. | `string` | `""` | no |
| existing_detailed_dataset_project_id | The project that holds the existing dataset named by `existing_detailed_dataset_id`. Defaults to `project_id`. Set it when the dataset lives in another project, such as the project of the billing account. | `string` | `null` | no |
| detailed_billing_export_dataset_id | Dataset ID used for the detailed billing export. Incompatible with `existing_detailed_dataset_id`. | `string` | `"detailed_billing_export"` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| detailed_dataset_id | The BigQuery dataset ID holding the detailed billing export. |
| detailed_dataset_project_id | The project holding the detailed billing export dataset. |
| project_id | The Project ID. |
<!-- END_TF_DOCS -->
