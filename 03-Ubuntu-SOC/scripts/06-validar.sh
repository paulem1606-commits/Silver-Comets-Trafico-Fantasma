#!/usr/bin/env bash

echo "===== SILVER COMETS - VALIDACION ====="

echo
echo "===== CONTENEDORES ====="

sudo docker ps --format 'table {{.Names}}\t{{.Status}}' |
grep -E 'NAMES|wazuh|silver-comets'

echo
echo "===== MOTOR WAZUH ====="

sudo docker exec single-node-wazuh.manager-1 \
/var/ossec/bin/wazuh-control status

echo
echo "===== FIRMAS IDS ====="

sudo docker exec silver-comets-suricata \
cat /etc/suricata/rules/local.rules

echo
echo "===== AGENTE UBUNTU ====="

systemctl is-active wazuh-agent

echo
echo "===== NFQUEUE ====="

sudo cat /proc/net/netfilter/nfnetlink_queue

echo
echo "===== FIREWALL INPUT ====="

sudo iptables -nvL INPUT --line-numbers

echo
echo "Validacion de solo lectura terminada."
