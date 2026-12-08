#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" != "--activar" && "${1:-}" != "--restaurar" ]]; then
    echo "Uso en VM nueva:"
    echo "bash $0 --activar"
    echo "bash $0 --restaurar"
    echo "No se realizaron cambios."
    exit 0
fi

if [[ -d "$HOME/wazuh-docker" || -d "$HOME/silver-comets" ]]; then
    echo "ABORTADO: laboratorio original detectado."
    exit 1
fi

if [[ ! -d "$HOME/silver-comets-runtime/ips" ]]; then
    echo "Primero prepare el IPS."
    exit 1
fi

REGLA=(
    -i ens33
    -s 192.168.158.128
    -d 10.10.0.20
    -p icmp
    --icmp-type echo-request
    -m comment --comment SILVER-IPS
    -j NFQUEUE --queue-num 42 --queue-bypass
)

case "$1" in
    --activar)
        if ! sudo awk '$1 == 42 {ok=1} END {exit !ok}' \
            /proc/net/netfilter/nfnetlink_queue; then
            echo "ABORTADO: cola NFQUEUE no disponible."
            exit 1
        fi

        if ! sudo iptables -C INPUT "${REGLA[@]}" 2>/dev/null; then
            sudo iptables -A INPUT "${REGLA[@]}"
        fi

        echo "Prueba IPS activada."
        ;;

    --restaurar)
        if sudo iptables -C INPUT "${REGLA[@]}" 2>/dev/null; then
            sudo iptables -D INPUT "${REGLA[@]}"
        fi

        echo "Regla temporal retirada."
        ;;
esac

sudo iptables -nvL INPUT --line-numbers
