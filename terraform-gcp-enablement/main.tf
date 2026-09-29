locals {
  resource_level = var.org_integration ? "ORGANIZATION" : "PROJECT"
  project_id     = length(var.project_id) > 0 ? var.project_id : data.google_project.selected[0].project_id

  exclude_folders  = length(var.folders_to_exclude) != 0
  explicit_folders = length(var.folders_to_include) != 0

  service_account_name = var.use_existing_service_account ? (
    var.service_account_name
    ) : (
    length(var.service_account_name) > 0 ? var.service_account_name : "${var.prefix}-${random_id.uniq.hex}"
  )

  service_account_json_key = jsondecode(var.use_existing_service_account ? (
    base64decode(var.service_account_private_key)
    ) : (
    base64decode(module.cxm_cfg_svc_account.private_key)
  ))

  skip_iam_grants = var.use_existing_service_account && var.skip_iam_grants

  default_project_roles = local.skip_iam_grants ? [] : [
    "roles/browser",
    "roles/cloudasset.viewer",
    "roles/billing.viewer",
    "roles/viewer"
  ]

  default_organization_roles = local.skip_iam_grants ? [] : [
    "roles/browser",
    "roles/cloudasset.viewer",
    "roles/billing.viewer",
    "roles/viewer"
  ]

  # if org_integration is false, project_roles = local.default_project_roles
  project_roles = var.org_integration ? [] : local.default_project_roles

  # if org_integration is true, organization_roles = local.default_organization_roles
  organization_roles = local.skip_iam_grants ? [] : (
    (var.org_integration && !(local.exclude_folders || local.explicit_folders)) ? (
      local.default_organization_roles
      ) : (
      (var.org_integration && (local.exclude_folders || local.explicit_folders)) ? (
        ["roles/resourcemanager.organizationViewer"]
        ) : (
        []
      )
    )
  )

  default_folder_roles = local.skip_iam_grants ? [] : (
    (var.org_integration && (local.exclude_folders || local.explicit_folders)) ? (
      [
        "roles/browser",
        "roles/cloudasset.viewer",
        "roles/billing.viewer",
        "roles/viewer",
        google_organization_iam_custom_role.cxm_custom_organization_role[0].name
      ]
      ) : (
      []
    )
  )

  folders = [
    (var.org_integration && local.exclude_folders) ? (
      setsubtract(data.google_folders.my_org_folders[0].folders[*].name, var.folders_to_exclude)
      ) : (
      var.org_integration && local.explicit_folders) ? (
      var.folders_to_include
      ) : (
      toset([])
  )]

  root_projects = [
    (var.org_integration && local.exclude_folders && var.include_root_projects) ? toset(data.google_projects.my_org_projects[0].projects[*].project_id) : toset([])
  ]

  folder_roles = (var.org_integration && (local.exclude_folders || local.explicit_folders)) ? (
    setproduct(local.folders[0][*], local.default_folder_roles)
    ) : (
    []
  )

  root_project_roles = (var.org_integration && var.include_root_projects) ? (
    setproduct(local.root_projects[0][*], local.default_folder_roles)
    ) : (
    []
  )
}

resource "random_id" "uniq" {
  byte_length = 4
}

data "google_project" "selected" {
  count = length(var.project_id) > 0 ? 0 : 1
}

module "cxm_cfg_svc_account" {
  source               = "../terraform-gcp-service-account"
  dry_run              = var.use_existing_service_account ? true : false
  service_account_name = local.service_account_name
  project_id           = local.project_id
}

###############################################################################
#
# Project Level Integration
#
###############################################################################
resource "google_project_iam_custom_role" "cxm_custom_project_role" {
  project     = local.project_id
  role_id     = "cxmFinOpsRole_${random_id.uniq.hex}"
  title       = "Cloud ex Machina FinOps Role"
  description = "Cloud ex Machina FinOps Role"
  permissions = ["bigquery.datasets.get", "compute.projects.get", "pubsub.topics.get", "storage.buckets.get", "compute.sslPolicies.get"]
  count       = local.skip_iam_grants ? 0 : (local.resource_level == "PROJECT" ? 1 : 0)
}


resource "google_project_iam_member" "cxm_custom_project_role_binding" {
  project    = local.project_id
  role       = google_project_iam_custom_role.cxm_custom_project_role[0].name
  member     = "serviceAccount:${local.service_account_json_key.client_email}"
  depends_on = [google_project_iam_custom_role.cxm_custom_project_role]
  count      = local.skip_iam_grants ? 0 : (local.resource_level == "PROJECT" ? 1 : 0)
}

resource "google_project_iam_member" "for_cxm_service_account" {
  for_each = toset(local.project_roles)
  project  = local.project_id
  role     = each.value
  member   = "serviceAccount:${local.service_account_json_key.client_email}"
}

###############################################################################
#
# GCP Organization Level Integration
#
###############################################################################
data "google_folders" "my_org_folders" {
  count     = (var.org_integration && local.exclude_folders) ? 1 : 0
  parent_id = "organizations/${var.organization_id}"
}

data "google_projects" "my_org_projects" {
  count  = (local.exclude_folders && var.include_root_projects) ? 1 : 0
  filter = "parent.id=${var.organization_id}"
}

resource "google_organization_iam_custom_role" "cxm_custom_organization_role" {
  role_id     = "cxmOrgFinOpsRole_${random_id.uniq.hex}"
  org_id      = var.organization_id
  title       = "Cloud ex Machina FinOps Role for GCP Organizations"
  description = "Cloud ex Machina FinOps Role for GCP Organizations"
  permissions = ["bigquery.datasets.get", "compute.projects.get", "pubsub.topics.get", "storage.buckets.get", "compute.sslPolicies.get"]
  count       = local.skip_iam_grants ? 0 : (local.resource_level == "ORGANIZATION" ? 1 : 0)
}

resource "google_organization_iam_member" "cxm_custom_organization_role_binding" {
  org_id     = var.organization_id
  role       = google_organization_iam_custom_role.cxm_custom_organization_role[0].name
  member     = "serviceAccount:${local.service_account_json_key.client_email}"
  depends_on = [google_organization_iam_custom_role.cxm_custom_organization_role]
  count      = local.skip_iam_grants ? 0 : (local.resource_level == "ORGANIZATION" ? 1 : 0)
}

resource "google_organization_iam_member" "for_cxm_service_account" {
  for_each = toset(local.organization_roles)
  org_id   = var.organization_id
  role     = each.value
  member   = "serviceAccount:${local.service_account_json_key.client_email}"
}

resource "google_folder_iam_member" "for_cxm_service_account" {
  count  = length(local.folder_roles)
  folder = local.folder_roles[count.index][0]
  role   = local.folder_roles[count.index][1]
  member = "serviceAccount:${local.service_account_json_key.client_email}"
}

resource "google_project_iam_member" "for_cxm_service_account_root_projects" {
  count   = length(local.root_project_roles)
  project = local.root_project_roles[count.index][0]
  role    = local.root_project_roles[count.index][1]
  member  = "serviceAccount:${local.service_account_json_key.client_email}"
}

resource "google_project_service" "required_apis" {
  for_each = var.required_config_apis
  project  = local.project_id
  service  = each.value

  disable_on_destroy = false
}
