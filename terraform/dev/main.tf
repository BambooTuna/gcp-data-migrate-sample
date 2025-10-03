module "main" {
  source           = "../modules/main"
  project_id       = local.project_id
  env              = local.env
  application_name = local.application_name
  db_tier          = "db-f1-micro"
  # CloudSQL の夜間自動停止/起動を有効にする: 23:00 JST から翌日 8:00 JST
  enable_cloudsql_scheduler      = true
  nat_ip_count                   = 0
}
