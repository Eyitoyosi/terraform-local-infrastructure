# 1. Fetch external data
data "http" "public_time" {
  url = "http://ip-api.com/json"
}

# 2. Local variables
locals {
  config_dir  = "${path.module}/config"
  secrets_dir = "${path.module}/secrets"
  reports_dir = "${path.module}/reports"

  report_header = "=== DEPLOYMENT REPORT [ENV: ${upper(var.environment)}] ==="
}

# 3. Generate random password
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# 4. Generate App Config
resource "local_file" "app_config" {
  filename = "${local.config_dir}/app.conf"
  content  = <<EOT
[Application]
environment = ${var.environment} 
port = ${var.app_port}       
status = active
EOT
}

# 5. Generate Database Config
resource "local_file" "db_config" {
  filename = "${local.config_dir}/database.conf"

  content = <<EOT
[Database]
username = ${var.db_username} 
host = localhost
password_managed_by = ${random_password.db_password.id} 
password_resource_id = ${random_password.db_password.id}
EOT
}

# 6. Generate Password File
resource "local_file" "db_password_file" {
  filename = "${local.secrets_dir}/db_password.txt"
  content  = random_password.db_password.result

  depends_on = [
    local_file.app_config
  ]

  lifecycle {
    prevent_destroy = false
    ignore_changes  = [content]
  }
}

# 7. Generate Final Deployment Report
resource "local_file" "deployment_report" {
  filename = "${local.reports_dir}/deployment_report.txt"
  content  = <<EOT
${local.report_header}
Timestamp: ${timestamp()}

External Data Source Verification:
- Target Verification API Connection Status: ${jsondecode(data.http.public_time.response_body).status}
- Host Machine country: ${jsondecode(data.http.public_time.response_body).country}
- Host Machine Local Timezone Zone: ${jsondecode(data.http.public_time.response_body).timezone}
- Host Machine Physical Country Location: ${jsondecode(data.http.public_time.response_body).country}

Generated Structure Verification:
- App Config Path: ${local_file.app_config.filename}
- DB Config Path: ${local_file.db_config.filename}
- Secrets Path: ${local_file.db_password_file.filename}
EOT
}