#!/usr/bin/env bash
set -euo pipefail

echo "===== SILVER COMETS - SURICATA IDS ====="

if [[ "${1:-}" != "--instalar" ]]; then
    echo "Instalador para una VM nueva."
    echo "Uso: bash $0 --instalar"
    echo "No se realizaron cambios."
    exit 0
fi

SOC="$(cd "$(dirname "$0")/.." && pwd)"
BASE="$HOME/silver-comets-runtime/ids"
IMG="jasonish/suricata:7.0.3"

CONTENEDORES="$(sudo docker ps -a --format '{{.Names}}')"

if echo "$CONTENEDORES" | grep -qi suricata; then
    echo "ABORTADO: existe un contenedor Suricata."
    exit 1
fi

if [[ -d "$BASE" || -d "$HOME/wazuh-docker" ]]; then
    echo "ABORTADO: existe una instalacion previa."
    exit 1
fi

if systemctl is-active --quiet suricata; then
    echo "ABORTADO: Suricata nativo esta activo."
    exit 1
fi

if ! ip -4 addr show ens33 | grep -q '10.10.0.20/24'; then
    echo "Revise la interfaz ens33 y la IP del laboratorio."
    exit 1
fi

mkdir -p "$BASE/config/suricata/etc/rules"
mkdir -p "$BASE/config/suricata/data"

ETC="$BASE/config/suricata/etc"
DATA="$BASE/config/suricata/data"

sudo install -d /var/log/suricata

for archivo in suricata.yaml classification.config reference.config threshold.config update.yaml; do
    cp "$SOC/suricata/$archivo" "$ETC/"
done

cp "$SOC/suricata/local.rules" "$ETC/rules/"
cp "$SOC/docker/compose.suricata.yml" "$BASE/"

sudo docker pull "$IMG"

echo "Descargando reglas ET Open..."

sudo docker run --rm \
    -v "$ETC:/etc/suricata" \
    -v "$DATA:/var/lib/suricata" \
    --entrypoint suricata-update \
    "$IMG"

echo "Validando configuracion y firmas..."

sudo docker run --rm --network none \
    -v "$ETC:/etc/suricata" \
    -v "$DATA:/var/lib/suricata" \
    --entrypoint suricata \
    "$IMG" -T -c /etc/suricata/suricata.yaml \
    --set unix-command.enabled=no

cd "$BASE"

sudo docker compose -p silver-comets-ids \
    -f compose.suricata.yml config --quiet

sudo docker compose -p silver-comets-ids \
    -f compose.suricata.yml up -d

sudo docker ps --filter name=silver-comets-suricata

echo "Despliegue IDS terminado."
echo "Revise los registros y el estado del motor."
