resource "google_compute_network" "this" {
  project                 = var.project_id
  name                    = var.application_name
  provider                = google-beta
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "this" {
  project       = var.project_id
  name          = var.application_name
  provider      = google-beta
  ip_cidr_range = "10.0.0.0/16"
  region        = local.region
  network       = google_compute_network.this.id
}

# IP固定したい場合・Natが必要な場合
# resource "google_compute_address" "this" {
#   count = var.nat_ip_count
#   name  = "${local.prefix}-${count.index}"
# }
#
# resource "google_compute_router" "this" {
#   name    = var.application_name
#   region  = google_compute_subnetwork.this.region
#   network = google_compute_network.this.id
# }
#
# resource "google_compute_router_nat" "this" {
#   name                               = var.application_name
#   router                             = google_compute_router.this.name
#   region                             = google_compute_router.this.region
#   nat_ip_allocate_option             = "MANUAL_ONLY"
#   nat_ips                            = google_compute_address.this[*].name
#   source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
# }
