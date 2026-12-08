#!/usr/bin/env bash
set -euo pipefail

echo "===== SILVER COMETS - IPS ====="

if [[ "${1:-}" != "--instalar" ]]; then
    echo "Uso en VM nueva: bash $0 --instalar"
    echo "No se realizaron cambios."
    exit 0
fi

if [[ -d "$HOME/wazuh-docker" || -d "$HOME/silver-comets" ]]; then
    echo "ABORTADO: laboratorio original detectado."
    exit 1
fi

SOC="$(cd "$(dirname "$0")/.." && pwd)"
ETC="$HOME/silver-comets-runtime/ids/config/suricata/etc"
IPS="$HOME/silver-comets-runtime/ips"
IMG="jasonish/suricata:7.0.3"

if [[ ! -f "$ETC/suricata.yaml" ]]; then
    echo "Primero instale Suricata IDS."
    exit 1
fi

if sudo docker container inspect silver-comets-ips >/dev/null 2>&1; then
    echo "ABORTADO: ya existe un contenedor IPS."
    exit 1
fi

sudo modprobe nfnetlink_queue

if sudo awk '$1 == 42 {encontrado=1} END {exit !encontrado}' \
    /proc/net/netfilter/nfnetlink_queue; then
    echo "ABORTADO: cola 42 ocupada."
    exit 1
fi

mkdir -p "$IPS/logs"
cp "$SOC/ips/ips.rules" "$IPS/"

sudo docker run -d \
    --name silver-comets-ips \
    --network host \
    --cap-add NET_ADMIN \
    --cap-add NET_RAW \
    --cap-add SYS_NICE \
    -e TZ=America/Panama \
    -v "$ETC:/etc/suricata:ro" \
    -v "$IPS:/ips" \
    --entrypoint suricata \
    "$IMG" \
    -c /etc/suricata/suricata.yaml \
    -S /ips/ips.rules \
    -q 42 \
    --set unix-command.enabled=no \
    --set stream.inline=yes \
    -l /ips/logs

echo "Contenedor IPS preparado."
echo "No se agregaron reglas a iptables."
echo "Compruebe que la cola 42 este disponible."
