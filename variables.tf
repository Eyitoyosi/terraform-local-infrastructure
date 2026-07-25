variable "environment" {
  type        = string
  description = "The target deployment enviroment is for production"
}

variable "app_port" {
  type        = number
  description = "The port where the application listens on."
}

variable "db_username" {
  type        = string
  description = "The master username for the Postgres database engine."
}