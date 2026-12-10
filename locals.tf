# ==============================================================================
# CXM GCP Integration - Local Values
# ==============================================================================

locals {
  # One service account is created here and shared by every feature module, so
  # the customer has a single credential to hand to CXM.
  service_account_name        = module.service_account.name
  service_account_email       = module.service_account.email
  service_account_private_key = module.service_account.private_key

  labels = merge({
    "managed-by" = "terraform"
    "cxm"        = "true"
  }, var.labels)
}
