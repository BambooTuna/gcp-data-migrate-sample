resource "google_project_service" "default" {
  for_each = toset([
    "iap.googleapis.com",
    "iam.googleapis.com",
    "run.googleapis.com",
    "dns.googleapis.com",
    "cloudscheduler.googleapis.com",
    "compute.googleapis.com",
    "sqladmin.googleapis.com",
    "secretmanager.googleapis.com",
    "workflows.googleapis.com",
  ])
  project                    = var.project_id
  service                    = each.value
  disable_dependent_services = true
  disable_on_destroy         = true
}
