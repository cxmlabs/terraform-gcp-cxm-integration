# ==============================================================================
# CXM GCP Integration - Root Module
# ==============================================================================
#
# Enables CXM (Cloud ex Machina) to read a GCP project or organization for
# FinOps analysis, cost optimization and infrastructure recommendations.
#
# Components:
# - Service Account: the identity CXM authenticates with
# - Enablement: IAM roles for asset discovery, plus the required GCP APIs
# - Billing: BigQuery detailed billing export dataset and read access to it
# - Audit Log: log sink to GCS, PubSub notification, and read access to both
#
# ==============================================================================

# ==============================================================================
# SERVICE ACCOUNT
# ==============================================================================

module "service_account" {
  source = "./terraform-gcp-service-account"

  project_id           = var.project_id
  service_account_name = var.service_account_name
}

# ==============================================================================
# ENABLEMENT (asset discovery)
# ==============================================================================

module "enablement" {
  source = "./terraform-gcp-enablement"

  count = var.enable_asset_discovery ? 1 : 0

  project_id      = var.project_id
  org_integration = var.org_integration
  organization_id = var.organization_id

  use_existing_service_account = true
  service_account_name         = local.service_account_name
  service_account_private_key  = local.service_account_private_key

  folders_to_include    = var.folders_to_include
  folders_to_exclude    = var.folders_to_exclude
  include_root_projects = var.include_root_projects
  skip_iam_grants       = var.skip_iam_grants

  prefix = var.prefix
}

# ==============================================================================
# BILLING (BigQuery detailed billing export)
# ==============================================================================

module "billing" {
  source = "./terraform-gcp-billing"

  count = var.enable_billing ? 1 : 0

  project_id = var.project_id

  use_existing_service_account = true
  service_account_name         = local.service_account_name
  service_account_private_key  = local.service_account_private_key

  billing_dataset_location             = var.billing_dataset_location
  existing_detailed_dataset_id         = var.existing_detailed_dataset_id
  existing_detailed_dataset_project_id = var.existing_detailed_dataset_project_id
  detailed_billing_export_dataset_id   = var.detailed_billing_export_dataset_id

  prefix = "${var.prefix}-billing"
  labels = local.labels
}

# ==============================================================================
# AUDIT LOG
# ==============================================================================

module "audit_log" {
  source = "./terraform-gcp-audit-log"

  count = var.enable_audit_log ? 1 : 0

  project_id      = var.project_id
  org_integration = var.org_integration
  organization_id = var.organization_id

  use_existing_service_account = true
  service_account_name         = local.service_account_name
  service_account_private_key  = local.service_account_private_key

  existing_bucket_name = var.audit_log_existing_bucket_name
  custom_bucket_name   = var.audit_log_custom_bucket_name
  bucket_region        = var.audit_log_bucket_region
  bucket_force_destroy = var.audit_log_bucket_force_destroy
  enable_ubla          = var.audit_log_enable_ubla
  lifecycle_rule_age   = var.audit_log_lifecycle_rule_age
  existing_sink_name   = var.audit_log_existing_sink_name

  k8s_filter              = var.audit_log_k8s_filter
  google_workspace_filter = var.audit_log_google_workspace_filter
  custom_filter           = var.audit_log_custom_filter

  folders_to_include    = var.folders_to_include
  folders_to_exclude    = tolist(var.folders_to_exclude)
  include_root_projects = var.include_root_projects

  prefix = "${var.prefix}-at"
  labels = local.labels
}

# ==============================================================================
# VALIDATION
# ==============================================================================

resource "terraform_data" "validate_org_integration" {
  count = var.org_integration ? 1 : 0

  lifecycle {
    precondition {
      condition     = var.organization_id != ""
      error_message = "organization_id is required when org_integration is true."
    }
  }
}
