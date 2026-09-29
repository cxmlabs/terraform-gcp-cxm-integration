# Single-project CXM integration.
#
# Grants CXM read access to one GCP project, creates the detailed billing export
# dataset and the audit log sink in that same project.

provider "google" {
  project = "my-cxm-project"
  region  = "us-central1"
}

module "cxm_integration" {
  source = "../.."

  project_id = "my-cxm-project"

  billing_dataset_location = "US"
  audit_log_bucket_region  = "US"

  labels = {
    environment = "production"
  }
}

output "cxm_onboarding" {
  value     = module.cxm_integration.cxm_onboarding_values
  sensitive = true
}
