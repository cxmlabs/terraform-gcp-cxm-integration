variable "required_apis" {
  type = map(any)
  default = {
    iam                  = "iam.googleapis.com"
    bigquery             = "bigquery.googleapis.com"
    bigquerydatatransfer = "bigquerydatatransfer.googleapis.com"
  }
  description = "APIs that need to be enabled in GCP for Cloud ex Machina to operate."
}

variable "project_id" {
  type        = string
  default     = ""
  description = "A project ID different from the default defined inside the provider."
  validation {
    condition     = can(regex("(^[a-z][a-z0-9-]{4,28}[a-z0-9]$|^$)", var.project_id))
    error_message = "The project_id variable must be a valid GCP project ID. It must be 6 to 30 lowercase ASCII letters, digits, or hyphens. It must start with a letter. Trailing hyphens are prohibited. Example: tokyo-rain-123."
  }
}

variable "use_existing_service_account" {
  type        = bool
  default     = false
  description = "Set this to true to use an existing Service Account."
}

variable "service_account_name" {
  type        = string
  default     = ""
  description = "The Service Account name (required when use_existing_service_account is set to true)."
}

variable "service_account_private_key" {
  type        = string
  default     = ""
  description = "The private key in JSON format, base64 encoded (required when use_existing_service_account is set to true)."
}

variable "prefix" {
  type        = string
  default     = "cxm-billing"
  description = "The prefix that will be use at the beginning of every generated resource."
}

variable "labels" {
  type        = map(string)
  default     = {}
  description = "Set of labels which will be added to the resources managed by the module."
}


variable "billing_dataset_location" {
  type        = string
  description = "Location used for BigQuery billing datasets."
  nullable    = false
}

variable "existing_detailed_dataset_id" {
  type        = string
  default     = ""
  description = "The name of an existing dataset that contains detailed billing data."
}

variable "existing_detailed_dataset_project_id" {
  type        = string
  default     = null
  description = "The project that holds the existing dataset named by `existing_detailed_dataset_id`. Defaults to `project_id`. Set it when the dataset lives in another project, such as the project of the billing account."
}

variable "detailed_billing_export_dataset_id" {
  type        = string
  default     = "detailed_billing_export"
  description = "Dataset ID used for the detailed billing export. Incompatible with `existing_detailed_dataset_id`."
  nullable    = false
}
