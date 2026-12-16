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
docker compose -f generate-indexer-certs.yml run --rm generator || true

# En Docker sobre macOS (Colima/Docker Desktop) el generador deja el directorio en modo 500 y
# no puede copiar root-ca-manager.*; ademas los uid 999/1000 no existen en el host. Lo completamos
# a mano y dejamos los certs legibles (lab local, solo localhost).
CERTS=config/wazuh_indexer_ssl_certs
chmod u+w "$CERTS"
cp -f "$CERTS/root-ca.pem" "$CERTS/root-ca-manager.pem"
cp -f "$CERTS/root-ca.key" "$CERTS/root-ca-manager.key"
chmod 644 "$CERTS"/*.pem "$CERTS"/*.key
[ -f "$CERTS/root-ca-manager.pem" ] || { echo "Faltan certificados"; exit 1; }

# El indexer exige vm.max_map_count >= 262144 en la VM de Docker (Colima)
command -v colima >/dev/null && colima ssh -- sudo sysctl -w vm.max_map_count=262144 >/dev/null || true
docker compose up -d
echo "Dashboard: https://localhost  (credenciales por defecto en el README oficial; cambiarlas)"
