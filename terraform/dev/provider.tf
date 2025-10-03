terraform {
  required_version = ">= 1.7"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 7.3.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 7.3.0"
    }
  }
  backend "gcs" {
    bucket = "webbing-474000-n6-terraform"
    prefix = "terraform/state"
  }
}

provider "google" {
  project = local.project_id
  default_labels = {
    "managed-by" = "terraform"
  }
}

provider "google-beta" {
  project = local.project_id
  default_labels = {
    "managed-by" = "terraform"
  }
}
