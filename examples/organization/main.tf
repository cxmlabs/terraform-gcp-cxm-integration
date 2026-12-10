# Organization-wide CXM integration.
#
# Grants CXM read access across the whole organization and creates the billing
# dataset and audit log sink in the project given by project_id.

provider "google" {
  project = "my-cxm-project"
  region  = "us-central1"
}

module "cxm_integration" {
  source = "../.."

  project_id      = "my-cxm-project"
  org_integration = true
  organization_id = "123456789012"

  # Optionally restrict the scope to specific folders. Leave both empty to cover
  # the entire organization.
  # folders_to_include = ["folders/1234567890"]
  # folders_to_exclude = ["folders/9876543210"]

  # To reuse an existing billing export dataset, set its ID and, when it lives in
  # another project than project_id, that project.
  # existing_detailed_dataset_id         = "detailed_billing_export"
  # existing_detailed_dataset_project_id = "my-billing-project"

  billing_dataset_location = "US"
  audit_log_bucket_region  = "US"
}

output "cxm_onboarding" {
  value     = module.cxm_integration.cxm_onboarding_values
  sensitive = true
}
