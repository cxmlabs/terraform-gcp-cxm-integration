# Plan-only, no credentials. The grant on an existing dataset is additive
# (an iam_member), so it cannot remove another roles/bigquery.dataViewer member,
# and it names its project.

mock_provider "google" {}
mock_provider "random" {}

variables {
  project_id                   = "my-cxm-project"
  billing_dataset_location     = "US"
  existing_detailed_dataset_id = "existing_billing"
}

run "existing_dataset_grant_is_additive" {
  command = plan

  assert {
    condition     = google_bigquery_dataset_iam_member.detailed_policies.role == "roles/bigquery.dataViewer"
    error_message = "The dataset grant must be a roles/bigquery.dataViewer member."
  }

  assert {
    condition     = google_bigquery_dataset_iam_member.detailed_policies.project == "my-cxm-project"
    error_message = "The dataset grant must name its project."
  }

  assert {
    condition     = google_bigquery_dataset_iam_member.detailed_policies.dataset_id == "existing_billing"
    error_message = "The dataset grant must target the existing dataset."
  }
}
