#!/bin/bash

M="single-node-wazuh.manager-1"
S="silver-comets-suricata"
BASE="$HOME/silver-comets"

sudo -v || exit 1
trap ':' INT

while true; do
    clear
    echo "============================================"
    echo "              SILVER COMETS"
    echo "         RETO 3 - TRAFICO FANTASMA"
    echo "============================================"
    echo "1. Infraestructura Docker y agentes"
    echo "2. Reglas Suricata y MITRE ATT&CK"
    echo "3. Resumen de alertas Wazuh"
    echo "4. Correlacion FortiGate + Suricata"
    echo "5. Active Response y bloqueos"
    echo "6. PCAP y evidencias"
    echo "7. Monitoreo EN VIVO"
    echo "8. Comparacion CON y SIN reglas"
    echo "9. Evidencias Suricata IPS - NFQUEUE"
    echo "0. Salir"
    echo "============================================"

    read -rp "Selecciona una opcion: " op
    clear

    case "$op" in
    1)
        sudo docker ps
        ip -br addr
        sudo docker exec "$M" /var/ossec/bin/agent_control -l
        ;;
    2)
        sudo docker exec "$S" cat /etc/suricata/rules/local.rules
        ;;
    3)
        sudo docker exec "$M" cat /var/ossec/logs/alerts/alerts.json |
        python3 -c '
import json, sys
from collections import Counter
c = Counter()
for line in sys.stdin:
    try:
        r = json.loads(line)["rule"]
        if "SILVER COMETS" in r["description"]:
            c[(r["id"], r["description"])] += 1
    except (ValueError, KeyError):
        continue
for (rid, desc), n in sorted(c.items()):
    print(rid, "|", n, "alertas |", desc)
print("TOTAL:", sum(c.values()))
'
        ;;
    4)
        sudo docker exec "$M" cat /var/ossec/logs/alerts/alerts.json |
        python3 -c '
import json, sys
from datetime import datetime
s, f = [], []
for line in sys.stdin:
    try:
        a = json.loads(line)
        rid = str(a["rule"]["id"])
        if rid == "100112":
            s.append(a)
        elif rid == "100113":
            f.append(a)
    except (ValueError, KeyError):
        continue

n = 0
sesiones = set()
for a in s:
    for b in f:
        x, y = a["data"], b["data"]
        campos = [
            ("src_ip", "srcip"),
            ("dest_ip", "dstip"),
            ("src_port", "srcport"),
            ("dest_port", "dstport")
        ]
        if not all(x.get(i) is not None and
                   str(x[i]) == str(y.get(j))
                   for i,j in campos):
            continue
        if str(x.get("proto")).upper() not in ("TCP","6"):
            continue
        if str(y.get("proto")).upper() not in ("TCP","6"):
            continue
        dt = abs((datetime.fromisoformat(a["timestamp"]) -
                  datetime.fromisoformat(b["timestamp"])).total_seconds())
        if dt > 120:
            continue
        n += 1
        sesiones.add(y.get("sessionid"))
        print("\n===== COINCIDENCIA =====")
        print("Origen:", x["src_ip"], x["src_port"])
        print("Destino:", x["dest_ip"], x["dest_port"])
        print("Suricata:", a["timestamp"])
        print("FortiGate:", b["timestamp"])
        print("Accion:", y.get("action"))
        print("Sesion:", y.get("sessionid"))
        print("Diferencia:", round(dt, 3), "s")
print("\nCoincidencias:", n)
print("Sesiones:", len(sesiones - {None}))
'
        ;;
    5)
        echo "===== HISTORIAL ACTIVE RESPONSE ====="
        sudo grep "SILVER COMETS:" /var/ossec/logs/active-responses.log
        echo "===== FIREWALL ACTUAL ====="
        sudo iptables -nvL INPUT --line-numbers
        ;;
    6)
        ls -lh "$BASE"/*.pcap
        echo "===== ANALISIS PCAP ====="
        sudo tcpdump -nn -r "$BASE/prueba-02-docker.pcap" -c 15
        ;;
    7)
        sudo watch -n 2 '
        date
        echo "===== SURICATA: ULTIMAS ALERTAS ====="
        grep "SILVER COMETS" /var/log/suricata/fast.log | tail -n 5
        echo "===== ACTIVE RESPONSE: HISTORIAL ====="
        grep "SILVER COMETS:" /var/ossec/logs/active-responses.log | tail -n 5
        echo "===== BLOQUEOS ACTUALES ====="
        iptables -nvL INPUT | grep SILVER-COMETS || echo "Sin bloqueo activo"
        '
        ;;
    8)
        cat "$BASE/comparacion-final.txt"
        ;;
    9)
        echo "===== SILVER COMETS - SURICATA IPS ====="
        echo
        echo "===== CONTENEDOR IPS ====="
        sudo docker ps -a --filter name=silver-comets-ips

        echo
        echo "===== REGLA IPS ====="
        cat "$BASE/ips-demo/ips.rules"

        echo
        echo "===== COLA NFQUEUE ====="
        sudo cat /proc/net/netfilter/nfnetlink_queue

        echo
        echo "===== EVIDENCIAS DE BLOQUEO ====="
        sudo grep "1000190:" "$BASE/ips-demo/logs/fast.log" | tail -n 10

        echo
        echo "===== ACCIONES REGISTRADAS ====="
        sudo grep '"signature_id":1000190' "$BASE/ips-demo/logs/eve.json" |
        grep -o '"action":"[^"]*"' | sort | uniq -c

        echo
        echo "===== ESTADO ACTUAL DEL FIREWALL ====="
        sudo iptables -nvL INPUT --line-numbers

        echo
        echo "Consulta de evidencias: ninguna defensa modificada."
        ;;
    0)
        exit 0
        ;;
    *)
        echo "Opcion incorrecta"
        ;;
    esac

    echo
    read -rp "Presiona ENTER para regresar..."
done
