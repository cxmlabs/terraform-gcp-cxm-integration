output "created" {
  value       = !var.dry_run
  description = "True if the service account was created successfully."
}

output "name" {
  value       = local.service_account_name
  description = "The Service Account name."
}

output "email" {
  value       = var.dry_run ? "" : google_service_account.cxm[0].email
  description = "The Service Account email."
}

output "project_id" {
  value       = local.project_id
  description = "The Project ID."
}

output "private_key" {
  value       = var.dry_run ? "" : google_service_account_key.cxm[0].private_key
  description = "The private key in JSON format, base64 encoded."
  sensitive   = true
}
