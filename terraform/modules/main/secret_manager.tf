resource "google_secret_manager_secret" "secrets" {
  for_each  = toset(local.secrets)
  secret_id = "${var.application_name}-${each.key}"
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "migrate_secrets" {
  for_each  = toset(local.secrets)
  project   = google_secret_manager_secret.secrets[each.value].project
  secret_id = google_secret_manager_secret.secrets[each.value].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.migrate.email}"
}
