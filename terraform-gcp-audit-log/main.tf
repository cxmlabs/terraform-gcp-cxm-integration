locals {
  project_id = length(var.project_id) > 0 ? var.project_id : data.google_project.selected[0].project_id

  bucket_name = length(var.existing_bucket_name) > 0 ? var.existing_bucket_name : (
    length(google_storage_bucket.cxm_bucket) > 0 ? google_storage_bucket.cxm_bucket[0].name : var.existing_bucket_name
  )

  sink_name = length(var.existing_sink_name) > 0 ? var.existing_sink_name : (
    var.org_integration ? "${var.prefix}-${var.organization_id}-cxm-sink-${random_id.uniq.hex}" : "${var.prefix}-cxm-sink-${random_id.uniq.hex}"
  )

  exclude_folders  = length(var.folders_to_exclude) != 0
  explicit_folders = length(var.folders_to_include) != 0

  # Writer identity per sink, keyed by the sink's own for_each or count key, which is known at plan.
  sink_writer_identities = merge(
    { for k, v in google_logging_organization_sink.cxm_organization_sink : "org/${k}" => v.writer_identity },
    { for k, v in google_logging_folder_sink.cxm_folder_sink : "folder/${k}" => v.writer_identity },
    { for k, v in google_logging_project_sink.cxm_root_project_sink : "root-project/${k}" => v.writer_identity },
    { for k, v in google_logging_project_sink.cxm_project_sink : "project/${k}" => v.writer_identity },
  )

  service_account_name = var.use_existing_service_account ? (
    var.service_account_name
    ) : (
    length(var.service_account_name) > 0 ? var.service_account_name : "${var.prefix}-${random_id.uniq.hex}"
  )

  service_account_json_key = jsondecode(var.use_existing_service_account ? (
    base64decode(var.service_account_private_key)
    ) : (
    base64decode(module.cxm_at_svc_account.private_key)
  ))

  bucket_roles = length(var.existing_sink_name) > 0 ? (
    {
      "roles/storage.objectViewer" = [
        "serviceAccount:${local.service_account_json_key.client_email}"
      ]
    }) : (
    {
      "roles/storage.admin" = [
        "projectEditor:${local.project_id}",
        "projectOwner:${local.project_id}"
      ],
      "roles/storage.objectViewer" = [
        "serviceAccount:${local.service_account_json_key.client_email}",
        "projectViewer:${local.project_id}"
      ]
  })

  # One entry per role and member. The static members are keyed by list position: the
  # service account email is unknown until apply, and a for_each key must be known.
  # Each sink writer is keyed by its sink, so adding or removing a sink moves no other grant.
  bucket_members = merge(
    merge([
      for role, members in local.bucket_roles : {
        for i, member in members : "${role}/${i}" => { role = role, member = member }
      }
    ]...),
    {
      for k, writer in local.sink_writer_identities : "roles/storage.objectCreator/${k}" => {
        role   = "roles/storage.objectCreator"
        member = writer
      }
    }
  )

  log_filter_map = {
    default                = "(protoPayload.@type=type.googleapis.com/google.cloud.audit.AuditLog) AND NOT (protoPayload.methodName:\"storage.objects\")"
    k8s_only               = "(protoPayload.@type=type.googleapis.com/google.cloud.audit.AuditLog) AND NOT (protoPayload.serviceName=\"k8s.io\") AND NOT (protoPayload.methodName:\"storage.objects\")"
    workspace_only         = "(protoPayload.@type=type.googleapis.com/google.cloud.audit.AuditLog) AND NOT (protoPayload.methodName:\"storage.objects\") AND NOT (protoPayload.serviceName:\"login.googleapis.com\")"
    k8s_workspace_combined = "(protoPayload.@type=type.googleapis.com/google.cloud.audit.AuditLog) AND NOT (protoPayload.serviceName=\"k8s.io\") AND NOT (protoPayload.serviceName:\"login.googleapis.com\") AND NOT (protoPayload.methodName:\"storage.objects\")"
  }

  log_filter = length(var.custom_filter) > 0 ? (var.custom_filter) : (
    !var.k8s_filter && !var.google_workspace_filter ? local.log_filter_map["default"] : (
      var.k8s_filter && !var.google_workspace_filter ?
      local.log_filter_map["k8s_only"] : (
        !var.k8s_filter && var.google_workspace_filter ?
        local.log_filter_map["workspace_only"] : (
          local.log_filter_map["k8s_workspace_combined"]
        )
      )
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
    )
  ]

  root_projects = [
    (var.org_integration && local.exclude_folders && var.include_root_projects) ? (
      toset(data.google_projects.my_org_projects[0].projects[*].project_id)
      ) : (
      toset([])
    )
  ]
}

resource "random_id" "uniq" {
  byte_length = 4
}

data "google_project" "selected" {
  count = length(var.project_id) > 0 ? 0 : 1
}

data "google_folders" "my_org_folders" {
  count     = (var.org_integration && local.exclude_folders) ? 1 : 0
  parent_id = "organizations/${var.organization_id}"
}

data "google_projects" "my_org_projects" {
  count  = (local.exclude_folders && var.include_root_projects) ? 1 : 0
  filter = "parent.id=${var.organization_id}"
}

resource "google_project_service" "required_apis" {
  for_each = var.required_apis
  project  = local.project_id
  service  = each.value

  disable_on_destroy = false
}

module "cxm_at_svc_account" {
  source               = "../terraform-gcp-service-account"
  dry_run              = var.use_existing_service_account ? true : false
  service_account_name = local.service_account_name
  project_id           = local.project_id
}

resource "google_storage_bucket" "cxm_bucket" {
  count                       = length(var.existing_bucket_name) > 0 ? 0 : 1
  project                     = local.project_id
  name                        = coalesce(var.custom_bucket_name, "${var.prefix}-${random_id.uniq.hex}")
  force_destroy               = var.bucket_force_destroy
  location                    = var.bucket_region
  depends_on                  = [google_project_service.required_apis]
  uniform_bucket_level_access = var.enable_ubla
  dynamic "lifecycle_rule" {
    for_each = var.lifecycle_rule_age > 0 ? [1] : []
    content {
      condition {
        age = var.lifecycle_rule_age
      }
      action {
        type = "Delete"
      }
    }
  }
  labels = merge(var.labels, var.bucket_labels)
}

# Additive: grants one member and leaves every other member of the role alone.
resource "google_storage_bucket_iam_member" "policies" {
  for_each = local.bucket_members
  bucket   = local.bucket_name
  role     = each.value.role
  member   = each.value.member
}

resource "google_pubsub_topic" "cxm_topic" {
  name       = "${var.prefix}-topic-${random_id.uniq.hex}"
  project    = local.project_id
  depends_on = [google_project_service.required_apis]
  labels     = merge(var.labels, var.pubsub_topic_labels)
}

# By calling this data source we are accessing the storage service
# account and therefore, Google will create it for us. If we don't
# ask for it, Google doesn't create it by default, more docs at:
# => https://cloud.google.com/storage/docs/projects#service-accounts
#
# If the service account is not there, we could add a local-exec
# provisioner to call an API that is documented at:
# => https://cloud.google.com/storage-transfer/docs/reference/rest/v1/googleServiceAccounts/get
data "google_storage_project_service_account" "cxm" {
  project = local.project_id
}

resource "google_pubsub_topic_iam_member" "topic_publisher" {
  member  = "serviceAccount:${data.google_storage_project_service_account.cxm.email_address}"
  role    = "roles/pubsub.publisher"
  project = local.project_id
  topic   = google_pubsub_topic.cxm_topic.name
}

resource "google_pubsub_subscription" "cxm_subscription" {
  project                    = local.project_id
  name                       = "${var.prefix}-${local.project_id}-cxm-subscription-${random_id.uniq.hex}"
  topic                      = google_pubsub_topic.cxm_topic.name
  ack_deadline_seconds       = 300
  message_retention_duration = "432000s"
  labels                     = merge(var.labels, var.pubsub_subscription_labels)
}

resource "google_logging_project_sink" "cxm_project_sink" {
  count                  = length(var.existing_sink_name) > 0 ? 0 : (var.org_integration ? 0 : 1)
  project                = local.project_id
  name                   = local.sink_name
  destination            = "storage.googleapis.com/${local.bucket_name}"
  unique_writer_identity = true

  filter = local.log_filter
}

resource "google_logging_organization_sink" "cxm_organization_sink" {
  count            = length(var.existing_sink_name) > 0 ? 0 : ((var.org_integration && !(local.exclude_folders || local.explicit_folders) ? 1 : 0))
  name             = local.sink_name
  org_id           = var.organization_id
  destination      = "storage.googleapis.com/${local.bucket_name}"
  include_children = true

  filter = local.log_filter
}

resource "google_logging_folder_sink" "cxm_folder_sink" {
  for_each         = local.folders[0]
  name             = local.sink_name
  folder           = each.value
  destination      = "storage.googleapis.com/${local.bucket_name}"
  include_children = true

  filter = local.log_filter
}

resource "google_logging_project_sink" "cxm_root_project_sink" {
  for_each               = local.root_projects[0]
  project                = each.value
  name                   = local.sink_name
  destination            = "storage.googleapis.com/${local.bucket_name}"
  unique_writer_identity = true

  filter = local.log_filter
}

resource "google_pubsub_subscription_iam_member" "cxm" {
  project      = local.project_id
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${local.service_account_json_key.client_email}"
  subscription = google_pubsub_subscription.cxm_subscription.name
}

resource "google_storage_notification" "cxm_notification" {
  bucket         = local.bucket_name
  payload_format = "JSON_API_V1"
  topic          = google_pubsub_topic.cxm_topic.id
  event_types    = ["OBJECT_FINALIZE"]

  depends_on = [
    google_pubsub_topic_iam_member.topic_publisher,
    google_storage_bucket_iam_member.policies
  ]
}

resource "google_project_iam_member" "for_cxm_service_account" {
  project = local.project_id
  role    = "roles/storage.objectViewer"
  member  = "serviceAccount:${local.service_account_json_key.client_email}"
}

resource "google_organization_iam_member" "for_cxm_service_account" {
  count  = var.org_integration ? 1 : 0
  org_id = var.organization_id
  role   = "roles/resourcemanager.organizationViewer"
  member = "serviceAccount:${local.service_account_json_key.client_email}"
}

# resource "google_pubsub_subscription" "cxm_api_gateway_notification" {
#   name  = "cxm-publish-audit-log-changes"
#   topic = google_pubsub_topic.cxm_topic.name

#   ack_deadline_seconds = 20

#   labels = merge(var.labels, var.pubsub_subscription_labels)

#   push_config {
#     push_endpoint = var.aws_notification_endpoint

#     attributes = {
#       x-goog-version = "v1"
#     }
#   }
# }
