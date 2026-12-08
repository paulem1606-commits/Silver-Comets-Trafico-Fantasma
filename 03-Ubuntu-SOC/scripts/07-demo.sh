#!/usr/bin/env bash

SOC="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$(cd "$SOC/.." && pwd)"

while true; do
    echo
    echo "==================================="
    echo "          SILVER COMETS"
    echo "          TRAFICO FANTASMA"
    echo "==================================="
    echo "1. Estado del SOC"
    echo "2. Firmas IDS y MITRE ATT&CK"
    echo "3. Firma IPS"
    echo "4. Comparacion PCAP"
    echo "5. Reglas personalizadas Wazuh"
    echo "6. Estado NFQUEUE"
    echo "7. Registros IPS"
    echo "0. Salir"

    read -rp "Seleccione: " opcion || break

    case "$opcion" in
        1)
            bash "$SOC/scripts/06-validar.sh"
            ;;
        2)
            cat "$SOC/suricata/local.rules"
            ;;
        3)
            cat "$SOC/ips/ips.rules"
            ;;
        4)
            cat "$REPO/07-Evidencias/comparacion-final.txt"
            ;;
        5)
            cat "$SOC"/wazuh/silver_comets_*.xml
            ;;
        6)
            sudo cat /proc/net/netfilter/nfnetlink_queue
            sudo iptables -nvL INPUT --line-numbers
            ;;
        7)
            LOG="$HOME/silver-comets-runtime/ips/logs/fast.log"

            if [[ ! -f "$LOG" ]]; then
                LOG="$HOME/silver-comets/ips-demo/logs/fast.log"
            fi

            if [[ -f "$LOG" ]]; then
                sudo grep "1000190:" "$LOG" | tail -n 15
            else
                echo "No hay registros IPS disponibles."
            fi
            ;;
        0)
            break
            ;;
        *)
            echo "Opcion incorrecta."
            ;;
    esac
done
