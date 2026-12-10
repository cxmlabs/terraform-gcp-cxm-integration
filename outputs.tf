# ==============================================================================
# CXM GCP Integration - Outputs
# ==============================================================================

output "cxm_onboarding_values" {
  description = <<-EOT
    Values to provide to CXM during onboarding. An organization install
    (`org_integration = true`) is required: `gcp_organization_id` is null
    otherwise, and the GCP datasource ID is derived from it. The billing export
    (`enable_billing = true`) is also required: `gcp_billing_project_id` and
    `gcp_billing_dataset_id` are null otherwise.

    Mapping to CXM:
    - `gcp_organization_id` -> the `gcp_organization_id` datasource field.
    - `gcp_billing_project_id` -> the `billing_project_id` datasource field.
    - `gcp_billing_dataset_id` -> the `billing_dataset_id` datasource field.
    - `gcp_service_account_email` and `gcp_service_account_private_key_pem` ->
      the Nango `google-service-account` connection credentials
      `serviceAccountEmailAddress` and `privateKey`.
    - `scopes` is not an output: it is set once on the Nango integration to
      `https://www.googleapis.com/auth/cloud-platform`.

    Contains the service account key. Retrieve it with
    `terraform output -json cxm_onboarding_values`.
  EOT
  sensitive   = true
  # Field names follow the Nango `google-service-account` provider
  # (serviceAccountEmailAddress, privateKey, scopes); CXM maps them to Google's
  # client_email / private_key.
  value = {
    gcp_project_id                      = module.service_account.project_id
    gcp_organization_id                 = var.org_integration ? var.organization_id : null
    gcp_service_account_name            = local.service_account_name
    gcp_service_account_email           = local.service_account_email
    gcp_service_account_private_key     = local.service_account_private_key
    gcp_service_account_private_key_pem = local.service_account_private_key == "" ? "" : jsondecode(base64decode(local.service_account_private_key)).private_key
    gcp_billing_project_id              = var.enable_billing ? module.billing[0].detailed_dataset_project_id : null
    gcp_billing_dataset_id              = var.enable_billing ? module.billing[0].detailed_dataset_id : null
    gcp_audit_log_bucket_name           = var.enable_audit_log ? module.audit_log[0].bucket_name : null
    gcp_audit_log_subscription_name     = var.enable_audit_log ? module.audit_log[0].pubsub_subscription_name : null
  }
}

# ==============================================================================
# IDENTITY
# ==============================================================================

output "project_id" {
  description = "The GCP project hosting the CXM resources."
  value       = module.service_account.project_id
}

output "service_account_name" {
  description = "Name of the service account CXM authenticates with."
  value       = local.service_account_name
}

output "service_account_email" {
  description = "Email of the service account CXM authenticates with."
  value       = local.service_account_email
}

output "service_account_private_key" {
  description = "The service account private key in JSON format, base64 encoded."
  sensitive   = true
  value       = local.service_account_private_key
}

# ==============================================================================
# BILLING
# ==============================================================================

output "billing_project_id" {
  description = "GCP project holding the detailed billing export dataset."
  value       = var.enable_billing ? module.billing[0].detailed_dataset_project_id : null
}

output "billing_dataset_id" {
  description = "BigQuery dataset ID holding the detailed billing export."
  value       = var.enable_billing ? module.billing[0].detailed_dataset_id : null
}

# ==============================================================================
# AUDIT LOG
# ==============================================================================

output "audit_log_bucket_name" {
  description = "GCS bucket the audit log sink writes to."
  value       = var.enable_audit_log ? module.audit_log[0].bucket_name : null
}

output "audit_log_sink_name" {
  description = "Name of the audit log sink."
  value       = var.enable_audit_log ? module.audit_log[0].sink_name : null
}

output "audit_log_pubsub_topic_name" {
  description = "PubSub topic notified when new audit log objects land in the bucket."
  value       = var.enable_audit_log ? module.audit_log[0].pubsub_topic_name : null
}

output "audit_log_pubsub_subscription_name" {
  description = "PubSub subscription CXM consumes audit log notifications from."
  value       = var.enable_audit_log ? module.audit_log[0].pubsub_subscription_name : null
}

# ==============================================================================
# FEATURE STATUS
# ==============================================================================

output "features_enabled" {
  description = "Summary of which features are enabled."
  value = {
    asset_discovery = var.enable_asset_discovery
    billing         = var.enable_billing
    audit_log       = var.enable_audit_log
    org_integration = var.org_integration
  }
}
