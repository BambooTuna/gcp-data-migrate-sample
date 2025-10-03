variable "project_id" {
  type = string
}

variable "application_name" {
  type = string
}

variable "env" {
  type = string
}

variable "db_tier" {
  type = string
}

variable "nat_ip_count" {
  type = number
}

variable "enable_cloudsql_scheduler" {
  description = "CloudSQL の夜間自動停止/起動を有効にする"
  type        = bool
  default     = false
}
