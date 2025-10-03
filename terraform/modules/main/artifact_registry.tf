resource "google_artifact_registry_repository" "default" {
  project       = var.project_id
  location      = local.region
  repository_id = var.application_name
  format        = "DOCKER"
  // タグがついている最新の 3 つを残して 10 日以上経過したイメージを削除
  cleanup_policies {
    id     = "delete_images"
    action = "DELETE"
    condition {
      tag_state  = "ANY"
      older_than = "864000s" // 10 日以上経過
    }
  }
  cleanup_policies {
    id     = "keep_latests"
    action = "KEEP"
    most_recent_versions {
      keep_count = 5
    }
  }
}
