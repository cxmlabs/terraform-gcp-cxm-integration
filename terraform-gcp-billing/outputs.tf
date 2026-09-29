output "detailed_dataset_id" {
  value       = local.detailed_dataset_id
  description = "The BigQuery dataset ID holding the detailed billing export."
}

output "project_id" {
  value       = local.project_id
  description = "The Project ID."
}
