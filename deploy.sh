#!/bin/bash
set -euo pipefail

export IMAGE_TAG="${IMAGE_TAG:-$(date +%Y%m%d%H%M%S)}"

echo "[1] Skapar Container Registrey"
terraform -chdir=infra/registrey init -input=false
terraform -chdir=infra/registrey apply -auto-approve -input=false

export ACR_LOGIN_SERVER="$terraform -chdir=infra/registrey output -raw acr_login_server"
ACR_NAME="$(terraform -chdir=infra/registrey output -raw acr_name)"

echo "[2] Loggar in, bygger och pushar alla images via Docker Compose"
az acr login --name "$ACR_NAME"
docker compose build
docker compose push

echo "[3] Driftsätter appen med $IMAGE_TAG"
terraform -chdir=infra/apps init -input=false
terraform -chdir=infra/apps apply -auto-approve -input=false -var="image_tag=$IMAGE_TAG"
