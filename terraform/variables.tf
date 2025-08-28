variable "project_id" {
  description = "Project ID onde o dataset será criado"
  type        = string
}

variable "region" {
  description = "Região/Location para recursos (não usado pelo BigQuery, mas útil)"
  type        = string
  default     = "us-central1"
}

variable "dataset_id" {
  description = "ID do dataset BigQuery para receber o export"
  type        = string
  default     = "billing_export"
}

variable "location" {
  description = "Localização do dataset (US, EU, etc.)"
  type        = string
  default     = "US"
}

variable "billing_service_account" {
  description = "Email da service account gerenciada pelo Cloud Billing que irá gravar no dataset"
  type        = string
  default     = "service-REPLACE@gcp-sa-cloudbilling.iam.gserviceaccount.com"
}