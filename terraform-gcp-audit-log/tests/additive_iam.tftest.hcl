# Plan-only, no credentials. The bucket grants are one additive iam_member per
# role and member, planned even though the sink writer identity and the service
# account key are unknown until apply.

mock_provider "google" {}
mock_provider "random" {}

variables {
  project_id    = "my-cxm-project"
  bucket_region = "US"
}

run "bucket_grants_are_additive" {
  command = plan

  assert {
    condition     = length(google_storage_bucket_iam_member.policies) == 5
    error_message = "Expected one member per role and member: 2 admin, 1 creator, 2 viewer."
  }

  assert {
    condition     = google_storage_bucket_iam_member.policies["roles/storage.objectCreator/project/0"].role == "roles/storage.objectCreator"
    error_message = "The sink writer must hold roles/storage.objectCreator."
  }
}

run "folder_writers_keyed_by_folder_1" {
  command = plan

  variables {
    org_integration    = true
    organization_id    = "123"
    folders_to_include = ["folders/2", "folders/3"]
  }

  assert {
    condition     = contains(keys(google_storage_bucket_iam_member.policies), "roles/storage.objectCreator/folder/folders/3")
    error_message = "The folders/3 sink writer must keep its key."
  }
}

run "folder_writers_keyed_by_folder_2" {
  command = plan

  variables {
    org_integration    = true
    organization_id    = "123"
    folders_to_include = ["folders/1", "folders/3"]
  }

  assert {
    condition     = contains(keys(google_storage_bucket_iam_member.policies), "roles/storage.objectCreator/folder/folders/3")
    error_message = "Adding folders/1 must not move the folders/3 sink writer key."
  }
}
