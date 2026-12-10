# Plan-only, no credentials. The grant on an existing dataset is additive
# (an iam_member), so it cannot remove another roles/bigquery.dataViewer member,
# and it names the project that holds the dataset.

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
    condition     = google_bigquery_dataset_iam_member.detailed_policies.dataset_id == "existing_billing"
    error_message = "The dataset grant must target the existing dataset."
  }

  # No dataset project given: the dataset is in project_id.
  assert {
    condition     = google_bigquery_dataset_iam_member.detailed_policies.project == "my-cxm-project"
    error_message = "The dataset grant must default to project_id."
  }

  assert {
    condition     = output.detailed_dataset_project_id == "my-cxm-project"
    error_message = "The dataset project output must default to project_id."
  }
}

run "dataset_in_another_project" {
  command = plan

  variables {
    existing_detailed_dataset_project_id = "billing-404310"
  }

  assert {
    condition     = google_bigquery_dataset_iam_member.detailed_policies.project == "billing-404310"
    error_message = "The dataset grant must name the project that holds the dataset, not project_id."
  }

  assert {
    condition     = output.detailed_dataset_project_id == "billing-404310"
    error_message = "The dataset project output must be the dataset's project."
  }

  assert {
    condition     = output.project_id == "my-cxm-project"
    error_message = "The service account project must stay project_id."
  }
}

run "created_dataset_stays_in_project_id" {
  command = plan

  variables {
    existing_detailed_dataset_id         = ""
    existing_detailed_dataset_project_id = "billing-404310"
  }

  assert {
    condition     = google_bigquery_dataset_iam_member.detailed_policies.project == "my-cxm-project"
    error_message = "A dataset this module creates lives in project_id; the dataset project applies to an existing dataset only."
  }
}
