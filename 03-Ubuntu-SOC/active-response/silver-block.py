#!/usr/bin/python3

import json
import sys
import subprocess
from datetime import datetime

msg = json.loads(sys.stdin.readline())
alert = msg["parameters"]["alert"]
data = alert["data"]
ip = data.get("src_ip")
action = msg.get("command")

# Limitar el bloqueo a nuestro laboratorio
reglas_permitidas = {
    "100110": "10.10.0.101",
    "100112": "192.168.158.128"
}

rule_id = str(alert["rule"]["id"])

if rule_id not in reglas_permitidas:
    sys.exit(0)

if ip != reglas_permitidas[rule_id]:
    sys.exit(0)

if data.get("dest_ip") != "10.10.0.20":
    sys.exit(0)

if action == "add":
    print(json.dumps({
        "version": 1,
        "origin": {
            "name": "silver-block.py",
            "module": "active-response"
        },
        "command": "check_keys",
        "parameters": {"keys": [ip]}
    }), flush=True)

    response = json.loads(sys.stdin.readline())

    if response.get("command") != "continue":
        sys.exit(0)

    operation = "-I"
    result = "BLOQUEADO"

elif action == "delete":
    operation = "-D"
    result = "DESBLOQUEADO"

else:
    sys.exit(0)

subprocess.run([
    "/usr/sbin/iptables", "-w", "5",
    operation, "INPUT",
    "-s", ip,
    "-m", "comment",
    "--comment", "SILVER-COMETS",
    "-j", "DROP"
], check=True)

with open("/var/ossec/logs/active-responses.log", "a") as log:
    log.write(
        f"{datetime.now().isoformat()} "
        f"SILVER COMETS: {ip} {result}\n"
    )
