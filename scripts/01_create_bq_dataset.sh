#!/usr/bin/env bash
# 01_create_bq_dataset.sh
# Uso: EDITAR as variáveis abaixo e executar: bash scripts/01_create_bq_dataset.sh
set -euo pipefail

PROJECT_ID="REPLACE_WITH_YOUR_PROJECT_ID"
DATASET_ID="billing_export"
LOCATION="US"

echo "Setando projeto no gcloud: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo "Criando dataset BigQuery: ${DATASET_ID} (location=${LOCATION})"
bq --location="${LOCATION}" mk --dataset --description "Dataset para exportação de faturamento" "${PROJECT_ID}:${DATASET_ID}"

echo "Dataset criado: ${PROJECT_ID}.${DATASET_ID}"