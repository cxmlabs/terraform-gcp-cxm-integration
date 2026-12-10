# ==============================================================================
# CXM GCP Integration - Variables
# ==============================================================================

# ------------------------------------------------------------------------------
# SCOPE
# ------------------------------------------------------------------------------

variable "project_id" {
  type        = string
  default     = ""
  description = "The GCP project that hosts the CXM resources (service account, billing dataset, audit log bucket). Defaults to the project configured in the provider."
  validation {
    condition     = can(regex("(^[a-z][a-z0-9-]{4,28}[a-z0-9]$|^$)", var.project_id))
    error_message = "The project_id variable must be a valid GCP project ID. It must be 6 to 30 lowercase ASCII letters, digits, or hyphens. It must start with a letter. Trailing hyphens are prohibited. Example: tokyo-rain-123."
  }
}

variable "org_integration" {
  type        = bool
  default     = false
  description = "Set to true to grant CXM organization-wide access instead of single-project access."
}

variable "organization_id" {
  type        = string
  default     = ""
  description = "The GCP organization ID. Required when org_integration is true."
}

variable "folders_to_include" {
  type        = set(string)
  default     = []
  description = "Root folders to include in an organization-level integration. Format is 'folders/1234567890'."
}

variable "folders_to_exclude" {
  type        = set(string)
  default     = []
  description = "Root folders to exclude from an organization-level integration. Format is 'folders/1234567890'."
}

variable "include_root_projects" {
  type        = bool
  default     = true
  description = "Include root-level projects when folders are excluded in an organization-level integration."
}

# ------------------------------------------------------------------------------
# IDENTITY
# ------------------------------------------------------------------------------

variable "service_account_name" {
  type        = string
  default     = ""
  description = "Name of the service account CXM authenticates with. Generated from the prefix when empty."
}

variable "skip_iam_grants" {
  type        = bool
  default     = false
  description = "Skip creation of the custom role and IAM grants, for customers managing IAM as code outside this module. WARNING - the integration fails unless the grants are in place before CXM crawls."
}

# ------------------------------------------------------------------------------
# FEATURES
# ------------------------------------------------------------------------------

variable "enable_asset_discovery" {
  type        = bool
  default     = true
  description = "Grant CXM read access to GCP resources for infrastructure analysis."
}

variable "enable_billing" {
  type        = bool
  default     = true
  description = "Create (or reuse) the BigQuery detailed billing export dataset and grant CXM read access to it."
}

variable "enable_audit_log" {
  type        = bool
  default     = true
  description = "Create the audit log sink, GCS bucket and PubSub notification, and grant CXM read access to them."
}

# ------------------------------------------------------------------------------
# BILLING
# ------------------------------------------------------------------------------

variable "billing_dataset_location" {
  type        = string
  default     = "US"
  description = "Location used for the BigQuery billing dataset."
  nullable    = false
}

variable "existing_detailed_dataset_id" {
  type        = string
  default     = ""
  description = "ID of an existing dataset that already holds the detailed billing export. Leave empty to create one."
}

variable "existing_detailed_dataset_project_id" {
  type        = string
  default     = null
  description = "Project that holds existing_detailed_dataset_id. Defaults to project_id. Set it when the existing dataset lives in another project, such as the project of the billing account."
}

variable "detailed_billing_export_dataset_id" {
  type        = string
  default     = "detailed_billing_export"
  description = "Dataset ID used for the detailed billing export. Incompatible with existing_detailed_dataset_id."
  nullable    = false
}

# ------------------------------------------------------------------------------
# AUDIT LOG
# ------------------------------------------------------------------------------

variable "audit_log_existing_bucket_name" {
  type        = string
  default     = ""
  description = "Name of an existing GCS bucket to send audit logs to. Leave empty to create one."
}

variable "audit_log_custom_bucket_name" {
  type        = string
  default     = null
  description = "Override the prefix-based name of the created audit log bucket."
}

variable "audit_log_bucket_region" {
  type        = string
  default     = "US"
  description = "Location of the created audit log bucket. Multi-region (EU, US, ASIA), single region or dual-region, per https://cloud.google.com/storage/docs/locations."
}

variable "audit_log_bucket_force_destroy" {
  type        = bool
  default     = false
  description = "Allow Terraform to destroy the audit log bucket even when it is not empty."
}

variable "audit_log_enable_ubla" {
  type        = bool
  default     = true
  description = "Enable Uniform Bucket Level Access on the audit log bucket."
}

variable "audit_log_lifecycle_rule_age" {
  type        = number
  default     = -1
  description = "Days to keep audit logs in the bucket before deletion. Leave at -1 to keep them indefinitely."
}

variable "audit_log_existing_sink_name" {
  type        = string
  default     = ""
  description = "Name of an existing log sink to reuse instead of creating one."
}

variable "audit_log_k8s_filter" {
  type        = bool
  default     = true
  description = "Filter GKE logs out of the audit log sink."
}

variable "audit_log_google_workspace_filter" {
  type        = bool
  default     = true
  description = "Filter Google Workspace login logs out of the audit log sink."
}

variable "audit_log_custom_filter" {
  type        = string
  default     = ""
  description = "Custom audit log filter. Supersedes audit_log_k8s_filter and audit_log_google_workspace_filter when set."
}

# ------------------------------------------------------------------------------
# NAMING
# ------------------------------------------------------------------------------

variable "prefix" {
  type        = string
  default     = "cxm"
  description = "Prefix applied to the name of every generated resource."
}

variable "labels" {
  type        = map(string)
  default     = {}
  description = "Labels added to the resources managed by this module."
}
