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
| cxm_at_svc_account | ../terraform-gcp-service-account | n/a |

### Resources

| Name | Type |
| ---- | ---- |
| [google_logging_folder_sink.cxm_folder_sink](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/logging_folder_sink) | resource |
| [google_logging_organization_sink.cxm_organization_sink](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/logging_organization_sink) | resource |
| [google_logging_project_sink.cxm_project_sink](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/logging_project_sink) | resource |
| [google_logging_project_sink.cxm_root_project_sink](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/logging_project_sink) | resource |
| [google_organization_iam_member.for_cxm_service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_member) | resource |
| [google_project_iam_member.for_cxm_service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_project_service.required_apis](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_service) | resource |
| [google_pubsub_subscription.cxm_subscription](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_subscription) | resource |
| [google_pubsub_subscription_iam_binding.cxm](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_subscription_iam_binding) | resource |
| [google_pubsub_topic.cxm_topic](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_topic) | resource |
| [google_pubsub_topic_iam_binding.topic_publisher](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_topic_iam_binding) | resource |
| [google_storage_bucket.cxm_bucket](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket) | resource |
| [google_storage_bucket_iam_binding.policies](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_iam_binding) | resource |
| [google_storage_notification.cxm_notification](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_notification) | resource |
| [random_id.uniq](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [google_folders.my_org_folders](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/folders) | data source |
| [google_project.selected](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/project) | data source |
| [google_projects.my_org_projects](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/projects) | data source |
| [google_storage_project_service_account.cxm](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/storage_project_service_account) | data source |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| required_apis | APIs that need to be enabled in GCP for Cloud ex Machina to operate. | `map(any)` | ```{ "iam": "iam.googleapis.com", "pubsub": "pubsub.googleapis.com", "resourcemanager": "cloudresourcemanager.googleapis.com", "serviceusage": "serviceusage.googleapis.com" }``` | no |
| org_integration | Set to `true` to configure an organization level integration. | `bool` | `false` | no |
| organization_id | The organization ID (required if org_integration is set to true). | `string` | `""` | no |
| project_id | A project ID different from the default defined inside the provider. | `string` | `""` | no |
| use_existing_service_account | Set this to true to use an existing Service Account. | `bool` | `false` | no |
| service_account_name | The Service Account name (required when use_existing_service_account is set to true). | `string` | `""` | no |
| service_account_private_key | The private key in JSON format, base64 encoded (required when use_existing_service_account is set to true). | `string` | `""` | no |
| existing_bucket_name | The name of an existing bucket you want to send the logs to. | `string` | `""` | no |
| custom_bucket_name | Override prefix based storage bucket name generation with custom name. | `string` | `null` | no |
| bucket_force_destroy | Force destroy bucket (if disabled, terraform will not be able do destroy non-empty bucket). | `bool` | `false` | no |
| bucket_region | The region where the new bucket will be created, valid values for Multi-regions are (EU, US or ASIA) alternatively you can set a single region or Dual-regions follow the naming convention as outlined in the GCP bucket locations documentation https://cloud.google.com/storage/docs/locations#available-locations\|string\|US\|false\|. | `string` | `"US"` | no |
| bucket_labels | Set of labels which will be added to the audit log bucket. | `map(string)` | `{}` | no |
| existing_sink_name | The name of an existing sink to be re-used for this integration. | `string` | `""` | no |
| prefix | The prefix that will be use at the beginning of every generated resource. | `string` | `"cxm-at"` | no |
| labels | Set of labels which will be added to the resources managed by the module. | `map(string)` | `{}` | no |
| enable_ubla | Boolean for enabling Uniform Bucket Level Access on the audit log bucket.  Default is true. | `bool` | `true` | no |
| lifecycle_rule_age | Number of days to keep audit logs in GCS bucket before deleting. Leave default to keep indefinitely. | `number` | `-1` | no |
| pubsub_topic_labels | Set of labels which will be added to the topic. | `map(string)` | `{}` | no |
| pubsub_subscription_labels | Set of labels which will be added to the subscription. | `map(string)` | `{}` | no |
| k8s_filter | Filter out GKE logs from GCP Audit Log sinks.  Default is true. | `bool` | `true` | no |
| google_workspace_filter | Filter out Google Workspace login logs from GCP Audit Log sinks.  Default is true. | `bool` | `true` | no |
| custom_filter | Customer defined Audit Log filter which will supersede all other filter options when defined. | `string` | `""` | no |
| folders_to_exclude | List of root folders to exclude in an organization-level integration.  Format is 'folders/1234567890'. | `list(string)` | `[]` | no |
| include_root_projects | Enables logic to include root-level projects if excluding folders.  Default is true. | `bool` | `true` | no |
| folders_to_include | List of root folders to include in an organization-level integration.  Format is 'folders/1234567890'. | `set(string)` | `[]` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| service_account_name | The Service Account name |
| service_account_private_key | The private key in JSON format, base64 encoded |
| bucket_name | The storage bucket name |
| pubsub_topic_name | The PubSub topic name |
| sink_name | The sink name |
| pubsub_subscription_name | The PubSub subscription name |
<!-- END_TF_DOCS -->
