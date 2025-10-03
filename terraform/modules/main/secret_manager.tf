resource "google_secret_manager_secret_iam_member" "migrate_secrets" {
  for_each  = toset(local.app_secrets)
  project   = google_secret_manager_secret.app_secrets[each.value].project
  secret_id = google_secret_manager_secret.app_secrets[each.value].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.migrate.email}"
}
