output "report_path" {
  value       = local_file.deployment_report.filename
  description = "The physical location of the generated deployment report."
}
