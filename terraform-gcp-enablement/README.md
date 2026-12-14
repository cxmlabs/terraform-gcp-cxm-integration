<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
| ---- | ------- |
| terraform | >= 1.5.0 |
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
| cxm_cfg_svc_account | ../terraform-gcp-service-account | n/a |

### Resources

| Name | Type |
| ---- | ---- |
| [google_folder_iam_member.for_cxm_service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/folder_iam_member) | resource |
| [google_organization_iam_custom_role.cxm_custom_organization_role](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_custom_role) | resource |
| [google_organization_iam_member.cxm_custom_organization_role_binding](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_member) | resource |
| [google_organization_iam_member.for_cxm_service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_member) | resource |
| [google_project_iam_custom_role.cxm_custom_project_role](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_custom_role) | resource |
| [google_project_iam_member.cxm_custom_project_role_binding](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_project_iam_member.for_cxm_service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_project_iam_member.for_cxm_service_account_root_projects](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_project_service.required_apis](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_service) | resource |
| [random_id.uniq](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [google_folders.my_org_folders](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/folders) | data source |
| [google_project.selected](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/project) | data source |
| [google_projects.my_org_projects](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/projects) | data source |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| org_integration | If set to true, configure an organization level integration. | `bool` | `false` | no |
| organization_id | The organization ID, required if org_integration is set to true. | `string` | `""` | no |
| project_id | A project ID different from the default defined inside the provider. | `string` | `""` | no |
| use_existing_service_account | Set this to true to use an existing Service Account. | `bool` | `false` | no |
| service_account_name | The Service Account name (required when use_existing_service_account is set to true). This can also be used to specify the new service account name when use_existing_service_account is set to false. | `string` | `""` | no |
| service_account_private_key | The private key in JSON format, base64 encoded (required when use_existing_service_account is set to true). | `string` | `""` | no |
| required_config_apis | APIs that need to be enabled in GCP for Cloud ex Machina to operate. | `map(any)` | ```{ "apikeys": "apikeys.googleapis.com", "bigquery": "bigquery.googleapis.com", "cloudasset_inventory": "cloudasset.googleapis.com", "cloudbilling": "cloudbilling.googleapis.com", "compute": "compute.googleapis.com", "containers": "container.googleapis.com", "dns": "dns.googleapis.com", "essentialcontacts": "essentialcontacts.googleapis.com", "iam": "iam.googleapis.com", "kms": "cloudkms.googleapis.com", "logging": "logging.googleapis.com", "pubsub": "pubsub.googleapis.com", "resourcemanager": "cloudresourcemanager.googleapis.com", "securitycenter": "securitycenter.googleapis.com", "serviceusage": "serviceusage.googleapis.com", "sqladmin": "sqladmin.googleapis.com", "storage_component": "storage-component.googleapis.com" }``` | no |
| prefix | The prefix that will be use at the beginning of every generated resource. | `string` | `"cxm"` | no |
| folders_to_exclude | List of root folders to exclude in an organization-level integration.  Format is 'folders/1234567890'. | `set(string)` | `[]` | no |
| include_root_projects | Enables logic to include root-level projects if excluding folders.  Default is true. | `bool` | `true` | no |
| folders_to_include | List of root folders to include in an organization-level integration.  Format is 'folders/1234567890'. | `set(string)` | `[]` | no |
| skip_iam_grants | Skip generation of custom role, and IAM grants to the Service Account, for customers who use IAM policy-as-code external to the Cloud ex Machina module. WARNING - integration will fail if grants are not in place prior to execution. 'use_existing_service_account' must also be set to `true`. | `bool` | `false` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| service_account_name | The Service Account name. |
| service_account_private_key | The private key in JSON format, base64 encoded. |
<!-- END_TF_DOCS -->
