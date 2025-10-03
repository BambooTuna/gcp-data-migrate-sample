locals {
  workflow_name = "data-migrate-workflow"
}

# Cloud Workflow用のサービスアカウント
resource "google_service_account" "workflow" {
  project      = var.project_id
  account_id   = "${var.application_name}-workflow"
  display_name = "${var.application_name}-workflow"
}

resource "google_project_iam_member" "workflow_run_admin" {
  project = var.project_id
  role    = "roles/run.admin"
  member  = "serviceAccount:${google_service_account.workflow.email}"
}

resource "google_project_iam_member" "workflow_workflows_invoker" {
  project = var.project_id
  role    = "roles/workflows.invoker"
  member  = "serviceAccount:${google_service_account.workflow.email}"
}

resource "google_project_iam_member" "workflow_log_writer" {
  project = var.project_id
  role    = "roles/logging.admin"
  member  = "serviceAccount:${google_service_account.workflow.email}"
}

# Workflowの定義ファイル
resource "google_workflows_workflow" "migrate" {
  project         = var.project_id
  name            = "${var.application_name}-${local.workflow_name}"
  region          = local.region
  description     = "Data migration workflow"
  service_account = google_service_account.workflow.email
  source_contents = templatefile("${path.root}/workflow_definition.yaml", {
    project_id = var.project_id
    region     = local.region
    job_name   = google_cloud_run_v2_job.migrate.name
  })
}
