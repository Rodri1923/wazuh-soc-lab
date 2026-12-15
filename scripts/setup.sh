#!/usr/bin/env bash
# Levanta Wazuh single-node usando el repo oficial wazuh/wazuh-docker.
# Uso: WAZUH_TAG=<tag> ./scripts/setup.sh   (el tag debe existir en wazuh-docker)
set -euo pipefail

: "${WAZUH_TAG:?Definir WAZUH_TAG, ej: WAZUH_TAG=v4.x.y (ver releases de wazuh/wazuh-docker)}"
WORKDIR="${WORKDIR:-$HOME/wazuh-lab}"

command -v docker >/dev/null || { echo "Falta docker"; exit 1; }
docker info >/dev/null 2>&1 || { echo "Docker no esta corriendo"; exit 1; }

mkdir -p "$WORKDIR" && cd "$WORKDIR"
[ -d wazuh-docker ] || git clone --depth 1 --branch "$WAZUH_TAG" https://github.com/wazuh/wazuh-docker.git
cd wazuh-docker/single-node

# El indexer necesita certificados antes del primer arranque
docker compose -f generate-indexer-certs.yml run --rm generator
docker compose up -d
echo "Dashboard: https://localhost  (credenciales por defecto en el README oficial; cambiarlas)"
