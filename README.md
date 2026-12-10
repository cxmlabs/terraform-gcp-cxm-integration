# terraform-gcp-cxm-integration

Grants CXM read access to a GCP project or organization.

## IAM grants are additive

The module grants each role with an additive `*_iam_member` resource, one per role and member. Applying it never removes an IAM member it did not create. Two module calls on the same dataset or bucket, such as one service account per CXM tenant, keep both grants. The dataset grant names its project explicitly: `existing_detailed_dataset_project_id` for an existing dataset (default `project_id`), so a billing dataset that lives in another project than the service account, such as `billing-404310.detailed_billing_export` with service accounts in `cxm-shared-services`, gets the grant on the right dataset. The `billing_project_id` output reports the same project. One limit: the provider's dataset IAM resources rewrite the dataset access list from the IAM policy, so they can drop entries that carry no role (authorized views, routines and datasets). The provider documents that `google_bigquery_dataset_access` and the dataset IAM resources conflict over the same access list, so do not manage those entries with `google_bigquery_dataset_access` beside this module. Before the first apply to an existing dataset, check its access list for such entries, and re-add any that the apply drops outside this module.

Two module calls on one bucket share the static bucket members: `projectEditor` and `projectOwner` on `roles/storage.admin`, and `projectViewer` on `roles/storage.objectViewer`. When the module creates the sink (`audit_log_existing_sink_name` is empty), each call declares them, but GCP holds one grant per member. **Destroying one call removes those three members for the other call too.** To avoid it, before you destroy a call, drop its copies from state so the destroy leaves the bucket alone, then keep the other call:

```sh
terraform state rm 'module.cxm_integration.module.audit_log[0].google_storage_bucket_iam_member.policies["roles/storage.admin/0"]'
terraform state rm 'module.cxm_integration.module.audit_log[0].google_storage_bucket_iam_member.policies["roles/storage.admin/1"]'
terraform state rm 'module.cxm_integration.module.audit_log[0].google_storage_bucket_iam_member.policies["roles/storage.objectViewer/1"]'
```

If you already destroyed a call, apply the other one again: it re-creates the missing members. The per-call grants (the service account and the sink writers) are not shared, so destroying a call removes only its own.

## Migrating an existing deployment

Earlier versions granted these roles with authoritative `*_iam_binding` resources. Switching to members changes the resource addresses, so Terraform plans to destroy each binding. **Destroying a binding removes every member of its role**, including the CXM grant that the new member resource just created.

Drop each binding from state before you apply, so the live grants stay in place. Terraform then creates the members, which is a no-op for a grant that already exists.

| Removed binding | Replaced by |
| --- | --- |
| `google_bigquery_dataset_iam_binding.detailed_policies` (`terraform-gcp-billing`) | `google_bigquery_dataset_iam_member.detailed_policies` |
| `google_storage_bucket_iam_binding.policies` (`terraform-gcp-audit-log`) | `google_storage_bucket_iam_member.policies` |
| `google_pubsub_topic_iam_binding.topic_publisher` (`terraform-gcp-audit-log`) | `google_pubsub_topic_iam_member.topic_publisher` |
| `google_pubsub_subscription_iam_binding.cxm` (`terraform-gcp-audit-log`) | `google_pubsub_subscription_iam_member.cxm` |

A `moved` block cannot do this: the resource type changes.

With Terraform 1.7 or later, add `removed` blocks next to the module call. Replace `cxm_integration` with the name of your module call. Write the module path without an instance key, even when the module has `count`. Drop the `module.billing` or `module.audit_log` lines for a feature you disabled.

```hcl
removed {
  from = module.cxm_integration.module.billing.google_bigquery_dataset_iam_binding.detailed_policies
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.cxm_integration.module.audit_log.google_storage_bucket_iam_binding.policies
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.cxm_integration.module.audit_log.google_pubsub_topic_iam_binding.topic_publisher
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.cxm_integration.module.audit_log.google_pubsub_subscription_iam_binding.cxm
  lifecycle {
    destroy = false
  }
}
```

With an older Terraform, run `terraform state rm` once per binding instead. `terraform state rm` takes the resource address, so it also drops every `for_each` instance:

```sh
terraform state rm 'module.cxm_integration.module.billing[0].google_bigquery_dataset_iam_binding.detailed_policies'
terraform state rm 'module.cxm_integration.module.audit_log[0].google_storage_bucket_iam_binding.policies'
terraform state rm 'module.cxm_integration.module.audit_log[0].google_pubsub_topic_iam_binding.topic_publisher'
terraform state rm 'module.cxm_integration.module.audit_log[0].google_pubsub_subscription_iam_binding.cxm'
```

Run `terraform plan` before you apply. It must show the four bindings as no longer managed, and no grant destroyed. If you call the submodules directly, drop the `module.cxm_integration.` prefix and the `[0]` instance keys.

Members that the old bindings had already removed stay removed: re-add them outside this module.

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
| terraform | n/a |

### Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| service_account | ./terraform-gcp-service-account | n/a |
| enablement | ./terraform-gcp-enablement | n/a |
| billing | ./terraform-gcp-billing | n/a |
| audit_log | ./terraform-gcp-audit-log | n/a |

### Resources

| Name | Type |
| ---- | ---- |
| [terraform_data.validate_org_integration](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| project_id | The GCP project that hosts the CXM resources (service account, billing dataset, audit log bucket). Defaults to the project configured in the provider. | `string` | `""` | no |
| org_integration | Set to true to grant CXM organization-wide access instead of single-project access. | `bool` | `false` | no |
| organization_id | The GCP organization ID. Required when org_integration is true. | `string` | `""` | no |
| folders_to_include | Root folders to include in an organization-level integration. Format is 'folders/1234567890'. | `set(string)` | `[]` | no |
| folders_to_exclude | Root folders to exclude from an organization-level integration. Format is 'folders/1234567890'. | `set(string)` | `[]` | no |
| include_root_projects | Include root-level projects when folders are excluded in an organization-level integration. | `bool` | `true` | no |
| service_account_name | Name of the service account CXM authenticates with. Generated from the prefix when empty. | `string` | `""` | no |
| skip_iam_grants | Skip creation of the custom role and IAM grants, for customers managing IAM as code outside this module. WARNING - the integration fails unless the grants are in place before CXM crawls. | `bool` | `false` | no |
| enable_asset_discovery | Grant CXM read access to GCP resources for infrastructure analysis. | `bool` | `true` | no |
| enable_billing | Create (or reuse) the BigQuery detailed billing export dataset and grant CXM read access to it. | `bool` | `true` | no |
| enable_audit_log | Create the audit log sink, GCS bucket and PubSub notification, and grant CXM read access to them. | `bool` | `true` | no |
| billing_dataset_location | Location used for the BigQuery billing dataset. | `string` | `"US"` | no |
| existing_detailed_dataset_id | ID of an existing dataset that already holds the detailed billing export. Leave empty to create one. | `string` | `""` | no |
| existing_detailed_dataset_project_id | Project that holds existing_detailed_dataset_id. Defaults to project_id. Set it when the existing dataset lives in another project, such as the project of the billing account. | `string` | `null` | no |
| detailed_billing_export_dataset_id | Dataset ID used for the detailed billing export. Incompatible with existing_detailed_dataset_id. | `string` | `"detailed_billing_export"` | no |
| audit_log_existing_bucket_name | Name of an existing GCS bucket to send audit logs to. Leave empty to create one. | `string` | `""` | no |
| audit_log_custom_bucket_name | Override the prefix-based name of the created audit log bucket. | `string` | `null` | no |
| audit_log_bucket_region | Location of the created audit log bucket. Multi-region (EU, US, ASIA), single region or dual-region, per https://cloud.google.com/storage/docs/locations. | `string` | `"US"` | no |
| audit_log_bucket_force_destroy | Allow Terraform to destroy the audit log bucket even when it is not empty. | `bool` | `false` | no |
| audit_log_enable_ubla | Enable Uniform Bucket Level Access on the audit log bucket. | `bool` | `true` | no |
| audit_log_lifecycle_rule_age | Days to keep audit logs in the bucket before deletion. Leave at -1 to keep them indefinitely. | `number` | `-1` | no |
| audit_log_existing_sink_name | Name of an existing log sink to reuse instead of creating one. | `string` | `""` | no |
| audit_log_k8s_filter | Filter GKE logs out of the audit log sink. | `bool` | `true` | no |
| audit_log_google_workspace_filter | Filter Google Workspace login logs out of the audit log sink. | `bool` | `true` | no |
| audit_log_custom_filter | Custom audit log filter. Supersedes audit_log_k8s_filter and audit_log_google_workspace_filter when set. | `string` | `""` | no |
| prefix | Prefix applied to the name of every generated resource. | `string` | `"cxm"` | no |
| labels | Labels added to the resources managed by this module. | `map(string)` | `{}` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| cxm_onboarding_values | Values to provide to CXM during onboarding. An organization install<br/>(`org_integration = true`) is required: `gcp_organization_id` is null<br/>otherwise, and the GCP datasource ID is derived from it. The billing export<br/>(`enable_billing = true`) is also required: `gcp_billing_project_id` and<br/>`gcp_billing_dataset_id` are null otherwise.<br/><br/>Mapping to CXM:<br/>- `gcp_organization_id` -> the `gcp_organization_id` datasource field.<br/>- `gcp_billing_project_id` -> the `billing_project_id` datasource field.<br/>- `gcp_billing_dataset_id` -> the `billing_dataset_id` datasource field.<br/>- `gcp_service_account_email` and `gcp_service_account_private_key_pem` -><br/>  the Nango `google-service-account` connection credentials<br/>  `serviceAccountEmailAddress` and `privateKey`.<br/>- `scopes` is not an output: it is set once on the Nango integration to<br/>  `https://www.googleapis.com/auth/cloud-platform`.<br/><br/>Contains the service account key. Retrieve it with<br/>`terraform output -json cxm_onboarding_values`. |
| project_id | The GCP project hosting the CXM resources. |
| service_account_name | Name of the service account CXM authenticates with. |
| service_account_email | Email of the service account CXM authenticates with. |
| service_account_private_key | The service account private key in JSON format, base64 encoded. |
| billing_project_id | GCP project holding the detailed billing export dataset. |
| billing_dataset_id | BigQuery dataset ID holding the detailed billing export. |
| audit_log_bucket_name | GCS bucket the audit log sink writes to. |
| audit_log_sink_name | Name of the audit log sink. |
| audit_log_pubsub_topic_name | PubSub topic notified when new audit log objects land in the bucket. |
| audit_log_pubsub_subscription_name | PubSub subscription CXM consumes audit log notifications from. |
| features_enabled | Summary of which features are enabled. |
<!-- END_TF_DOCS -->
