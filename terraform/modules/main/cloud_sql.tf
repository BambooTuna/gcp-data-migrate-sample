resource "google_sql_database_instance" "this" {
  name                = var.application_name
  region              = local.region
  database_version    = "POSTGRES_15"
  deletion_protection = false
  settings {
    tier      = var.db_tier
    disk_type = "PD_HDD"
    disk_size = 10

    # ベクター検索のパフォーマンス向上のためのメモリ設定
    database_flags {
      name  = "work_mem"
      value = "8192" # 8MB in KB
    }

    # 大量のベクターデータを扱う場合の設定
    database_flags {
      name  = "maintenance_work_mem"
      value = "32768" # 32MB in KB
    }

    # コネクション数の設定（アプリケーションとバッチ処理の同時接続対応）
    database_flags {
      name  = "max_connections"
      value = "500"
    }

    backup_configuration {
      enabled    = true
      start_time = "20:00" // JST : 05:00
    }
    maintenance_window {
      // 火曜日、6:00 — 7:00 JST
      day          = 1                                      // Monday
      hour         = 21                                     // JST : 06
      update_track = var.env == "dev" ? "canary" : "stable" // Dev だけ canary
    }
  }
}

resource "google_sql_database" "this" {
  name     = var.application_name
  instance = google_sql_database_instance.this.name
}

resource "google_sql_user" "this" {
  name     = var.application_name
  instance = google_sql_database_instance.this.name
  password = random_password.this.result
}

resource "random_password" "this" {
  length           = 16
  special          = true
  override_special = "!-_=+"
}

resource "google_secret_manager_secret_version" "this" {
  secret      = google_secret_manager_secret.app_secrets["db-password"].id
  secret_data = random_password.this.result
}

resource "google_project_iam_member" "cloudsql_client_migrate" {
  project = google_sql_database_instance.this.project
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.migrate.email}"
}

## 停止用 Cloud Scheduler
resource "google_cloud_scheduler_job" "cloud_sql_stop" {
  count            = var.enable_cloudsql_scheduler ? 1 : 0
  provider         = google-beta
  name             = "${var.application_name}-cloudsql-stop"
  description      = "Stop Cloud SQL Instance"
  schedule         = "0 23 * * 1-5"
  time_zone        = "Asia/Tokyo"
  attempt_deadline = "30s"
  paused           = false

  http_target {
    http_method = "PATCH"
    uri         = "https://sqladmin.googleapis.com/sql/v1beta4/projects/${var.project_id}/instances/${google_sql_database_instance.this.name}"
    headers = {
      Content-Type = "application/json"
    }
    body = base64encode(jsonencode({
      "settings" = {
        "activationPolicy" = "NEVER",
      }
    }))

    oauth_token {
      service_account_email = google_service_account.cloudsql_scheduler[0].email
    }
  }
}

## 起動用 Cloud Scheduler
resource "google_cloud_scheduler_job" "cloud_sql_start" {
  count            = var.enable_cloudsql_scheduler ? 1 : 0
  provider         = google-beta
  name             = "${var.application_name}-cloudsql-start"
  description      = "Start Cloud SQL Instance"
  schedule         = "0 8 * * 1-5"
  time_zone        = "Asia/Tokyo"
  attempt_deadline = "30s"
  paused           = false

  http_target {
    http_method = "PATCH"
    uri         = "https://sqladmin.googleapis.com/sql/v1beta4/projects/${var.project_id}/instances/${google_sql_database_instance.this.name}"
    headers = {
      Content-Type = "application/json"
    }
    body = base64encode(jsonencode({
      "settings" = {
        "activationPolicy" = "ALWAYS",
      }
    }))

    oauth_token {
      service_account_email = google_service_account.cloudsql_scheduler[0].email
    }
  }
}

## Cloud Scheduler で使用するサービスアカウント
resource "google_service_account" "cloudsql_scheduler" {
  count        = var.enable_cloudsql_scheduler ? 1 : 0
  provider     = google-beta
  account_id   = "${var.application_name}-cloudsql-scheduler"
  display_name = "Cloud SQL Scheduler service account"
  description  = "Cloud SQL Scheduler service account"
}

## サービスアカウントに権限を付与
resource "google_project_iam_member" "cloudsql_scheduler" {
  for_each = var.enable_cloudsql_scheduler ? {
    "cloudschedulerServiceAgent" = "roles/cloudscheduler.serviceAgent",
    "cloudsqlEditor"             = "roles/cloudsql.editor"
  } : {}

  project = var.project_id
  role    = each.value
  member  = google_service_account.cloudsql_scheduler[0].member
}
