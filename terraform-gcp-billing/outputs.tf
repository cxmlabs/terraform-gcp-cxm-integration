output "detailed_dataset_id" {
  value       = local.detailed_dataset_id
  description = "The BigQuery dataset ID holding the detailed billing export."
}

output "detailed_dataset_project_id" {
  value       = local.detailed_dataset_project_id
  description = "The project holding the detailed billing export dataset."
}

output "project_id" {
  value       = local.project_id
  description = "The Project ID."
}
