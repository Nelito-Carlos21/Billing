terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.0.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

resource "google_bigquery_dataset" "billing_export" {
  dataset_id  = var.dataset_id
  location    = var.location
  description = "Dataset criado para exportação de faturamento (billing)"
  labels = {
    managed_by = "billing-export-repo"
  }
}

# IAM binding - substitua billing_service_account com a conta gerenciada correta
resource "google_project_iam_member" "billing_writer" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:${var.billing_service_account}"
}