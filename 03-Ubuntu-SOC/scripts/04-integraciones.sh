#!/usr/bin/env bash
set -euo pipefail

echo "===== SILVER COMETS - INTEGRACIONES ====="

if [[ "${1:-}" != "--preparar" ]]; then
    echo "Uso en VM nueva: bash $0 --preparar"
    echo "No se realizaron cambios."
    exit 0
fi

if [[ -d "$HOME/wazuh-docker" ]]; then
    echo "ABORTADO: laboratorio original detectado."
    exit 1
fi

SOC="$(cd "$(dirname "$0")/.." && pwd)"
BASE="$HOME/silver-comets-runtime/wazuh-docker/single-node"
CONF="$BASE/config/wazuh_cluster/wazuh_manager.conf"

if [[ ! -f "$CONF" ]]; then
    echo "Primero prepare Wazuh con el instalador 02."
    exit 1
fi

python3 - "$CONF" "$SOC/wazuh/integraciones.xml.example" <<'PY'
import sys
import shutil
from pathlib import Path
import xml.etree.ElementTree as ET

p = Path(sys.argv[1])
fragmento = ET.parse(sys.argv[2]).getroot()
texto = p.read_text()
raiz = ET.fromstring("<root>" + texto + "</root>")

for bloque in raiz.findall(".//remote"):
    if bloque.findtext("connection") == "syslog":
        sys.exit("Ya existe Syslog. Revisar manualmente.")

for bloque in raiz.findall(".//localfile"):
    if bloque.findtext("location") == "/var/log/suricata/eve.json":
        sys.exit("Ya existe la integracion EVE JSON.")

nuevos = [
    ET.tostring(x, encoding="unicode")
    for x in fragmento
    if x.tag in ("remote", "localfile")
]

marca = "</ossec_config>"
if marca not in texto:
    sys.exit("Configuracion no reconocida.")

nuevo = texto.replace(
    marca, "\n" + "\n".join(nuevos) + "\n" + marca, 1
)

ET.fromstring("<root>" + nuevo + "</root>")

backup = p.with_name(p.name + ".bak-silver")
if backup.exists():
    sys.exit("Ya existe respaldo. Revisar antes de continuar.")

shutil.copy2(p, backup)
p.write_text(nuevo)
print("Integraciones Syslog y EVE preparadas.")
PY

cp "$SOC/docker/compose.integracion.yml" "$BASE/"

echo "Configuracion preparada."
echo "Active Response requiere registrar primero el agente."
echo "No se reiniciaron servicios."
