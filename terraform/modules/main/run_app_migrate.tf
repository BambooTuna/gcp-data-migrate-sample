locals {
  migrate_name = "migrate"
}

resource "google_service_account" "migrate" {
  project      = var.project_id
  account_id   = "${var.application_name}-${local.migrate_name}"
  display_name = "${var.application_name}-${local.migrate_name}"
}

resource "google_cloud_run_v2_job" "migrate" {
  project             = var.project_id
  name                = "${var.application_name}-${local.migrate_name}"
  location            = local.region
  deletion_protection = false
  template {
    task_count  = 1
    parallelism = 1
    template {
      service_account = google_service_account.migrate.email
      containers {
        image = "nginx:latest"
        # image = "asia-northeast1-docker.pkg.dev/${var.project_id}/${local.prefix}/${local.prefix}-migrate:8c960a8"
        resources {
          limits = {
            "cpu"    = "1000m"
            "memory" = "1Gi"
          }
        }
        env {
          name  = "ENV"
          value = var.env
        }
        env {
          name  = "DATABASE_URL"
          value = "mysql://${google_sql_user.this.name}:${google_sql_user.this.password}@localhost:3306/${google_sql_database.this.name}?socket=/cloudsql/${google_sql_database_instance.this.connection_name}"
        }
        env {
          name  = "OLD_DATABASE_URL"
          value = "mysql://${google_sql_user.this.name}:${google_sql_user.this.password}@localhost:3306/${google_sql_database.this.name}?socket=/cloudsql/${google_sql_database_instance.this.connection_name}"
        }
        env {
          name  = "GCLOUD_PROJECT_ID"
          value = var.project_id
        }
        volume_mounts {
          name       = "cloudsql"
          mount_path = "/cloudsql"
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = [
            google_sql_database_instance.this.connection_name,
          ]
        }
      }
    }
  }
  lifecycle {
    ignore_changes = [
      template[0].template[0].containers[0].image,
      client,
      client_version,
    ]
  }
}

