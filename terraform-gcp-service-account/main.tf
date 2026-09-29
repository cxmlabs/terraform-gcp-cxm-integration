locals {
  project_id = length(var.project_id) > 0 ? var.project_id : data.google_project.selected[0].project_id
  service_account_name = length(var.service_account_name) > 0 ? (
  var.service_account_name) : "cxm-svc-${random_id.uniq.hex}"

  # ponytail: dry_run gates every resource here so callers that already own a
  # service account (use_existing_service_account = true) do not create a stray
  # one. The root module relies on this to create exactly one service account.
  create = var.dry_run ? 0 : 1
}

resource "random_id" "uniq" {
  byte_length = 4
}

data "google_project" "selected" {
  count = length(var.project_id) > 0 ? 0 : 1
}

resource "google_service_account" "cxm" {
  count        = local.create
  project      = local.project_id
  account_id   = local.service_account_name
  display_name = local.service_account_name
}

resource "google_service_account_key" "cxm" {
  count              = local.create
  service_account_id = google_service_account.cxm[0].name
}

resource "local_sensitive_file" "private_key" {
  count    = local.create
  content  = base64decode(google_service_account_key.cxm[0].private_key)
  filename = "google_${local.project_id}_private_key_svc_${random_id.uniq.hex}.json"
}
