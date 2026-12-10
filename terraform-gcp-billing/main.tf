locals {
  project_id = length(var.project_id) > 0 ? var.project_id : data.google_project.selected[0].project_id

  service_account_json_key = jsondecode(var.use_existing_service_account ? (
    base64decode(var.service_account_private_key)
    ) : (
    base64decode(module.cxm_billing_svc_account.private_key)
  ))

  service_account_name = var.use_existing_service_account ? (
    var.service_account_name
    ) : (
    length(var.service_account_name) > 0 ? var.service_account_name : "${var.prefix}-${random_id.uniq.hex}"
  )

  default_project_roles = [
    "roles/bigquery.jobUser"
  ]

  # The existing dataset can live in another project than the service account.
  detailed_dataset_project_id = length(var.existing_detailed_dataset_id) > 0 ? coalesce(var.existing_detailed_dataset_project_id, local.project_id) : local.project_id

  detailed_dataset_id = length(var.existing_detailed_dataset_id) > 0 ? var.existing_detailed_dataset_id : (
    length(google_bigquery_dataset.detailed_billing_export_dataset) > 0 ? google_bigquery_dataset.detailed_billing_export_dataset[0].dataset_id : var.detailed_billing_export_dataset_id
  )

}

resource "random_id" "uniq" {
  byte_length = 4
}

data "google_project" "selected" {
  count = length(var.project_id) > 0 ? 0 : 1
}

resource "google_project_service" "required_apis" {
  for_each = var.required_apis
  project  = local.project_id
  service  = each.value

  disable_on_destroy = false
}

module "cxm_billing_svc_account" {
  source               = "../terraform-gcp-service-account"
  dry_run              = var.use_existing_service_account ? true : false
  service_account_name = local.service_account_name
  project_id           = local.project_id
}

resource "google_project_iam_member" "for_cxm_service_account" {
  for_each = toset(local.default_project_roles)
  project  = local.project_id
  role     = each.value
  member   = "serviceAccount:${local.service_account_json_key.client_email}"
}

# Additive: grants one member and leaves every other member of the role alone.
resource "google_bigquery_dataset_iam_member" "detailed_policies" {
  project    = local.detailed_dataset_project_id
  dataset_id = local.detailed_dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${local.service_account_json_key.client_email}"
}

resource "google_bigquery_dataset" "detailed_billing_export_dataset" {
  count         = length(var.existing_detailed_dataset_id) > 0 ? 0 : 1
  dataset_id    = var.detailed_billing_export_dataset_id
  friendly_name = "Detailed usage cost data"
  description   = "Contains detailed Cloud Billing account cost usage information. Includes everything in the standard usage cost data plus resource-level cost data, like a virtual machine or SSD that generates service usage."
  location      = var.billing_dataset_location
  project       = local.project_id
  labels        = var.labels
}
