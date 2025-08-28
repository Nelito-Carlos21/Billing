#!/usr/bin/env bash
# 02_grant_bq_permissions.sh
# Uso: EDITAR as variáveis abaixo e executar: bash scripts/02_grant_bq_permissions.sh
set -euo pipefail

PROJECT_ID="REPLACE_WITH_YOUR_PROJECT_ID"
SERVICE_ACCOUNT="REPLACE_WITH_BILLING_SERVICE_ACCOUNT_EMAIL" # exemplo: service-12345@gcp-sa-cloudbilling.iam.gserviceaccount.com

echo "Concedendo roles/bigquery.dataEditor ao service account: ${SERVICE_ACCOUNT} no projeto ${PROJECT_ID}"
gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${SERVICE_ACCOUNT}" \
  --role="roles/bigquery.dataEditor"

echo "Permissão concedida. Verifique no Console -> IAM para confirmar."