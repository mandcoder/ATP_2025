#!/bin/bash
set -euo pipefail

export IMAGE_TAG="${IMAGE_TAG:-$(date +%Y%m%d%H%M%S)}"

echo "1 --- Skapar Container Registrey ---"
echo "------------------------------------"
terraform -chdir=infra/registry init -input=false
terraform -chdir=infra/registry apply -auto-approve -input=false

ACR_NAME="$(terraform -chdir=infra/registry output -raw acr_name)"

KV_NAME="$(terraform -chdir=infra/registry output -raw kv_name)"

echo "1.b --- Laddar upp secrets till Key Vault ---"

az keyvault secret set --vault-name "$KV_NAME" --name streamlit-secrets \
  --file "$HOME/.serve-stream/secrets.toml" --output none

az keyvault secret set --vault-name "$KV_NAME" --name dashboard-rsa-key \
  --file "$HOME/.ssh/dashboard_rsa_key.p8" --output none

echo "2 --- Bygger imagen i Azure Container Registry ---"
echo "--------------------------------------------------"
az acr build --registry "$ACR_NAME" --image "serve-stream:$IMAGE_TAG" --platform linux/amd64 .

echo "3 --- Driftsätter appen med $IMAGE_TAG ----"
echo "-------------------------------------------"
terraform -chdir=infra/apps init -input=false
terraform -chdir=infra/apps apply -auto-approve -input=false -var="image_tag=$IMAGE_TAG"

