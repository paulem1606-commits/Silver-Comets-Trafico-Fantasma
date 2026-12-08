#!/usr/bin/env bash
set -euo pipefail

echo "===== SILVER COMETS - WAZUH ====="

if [[ "${1:-}" != "--instalar" ]]; then
    echo "Instalador para una VM nueva."
    echo "Uso: bash $0 --instalar"
    echo "No se realizaron cambios."
    exit 0
fi

VERSION="v4.14.8"
DESTINO="$HOME/silver-comets-runtime/wazuh-docker"
URL="https://github.com/wazuh/wazuh-docker.git"

CONTENEDORES="$(sudo docker ps -a --format '{{.Names}}')"

if echo "$CONTENEDORES" | grep -qi wazuh; then
    echo "ABORTADO: existe una instalacion Wazuh."
    exit 1
fi

if [[ -d "$HOME/wazuh-docker" || -e "$DESTINO" ]]; then
    echo "ABORTADO: existe una instalacion previa."
    exit 1
fi

if [[ "$(sysctl -n vm.max_map_count)" -lt 262144 ]]; then
    echo "Configure vm.max_map_count antes de continuar."
    exit 1
fi

echo "Comprobando version oficial..."

if ! git ls-remote --exit-code --tags "$URL" \
    "refs/tags/$VERSION" >/dev/null; then
    echo "Version no disponible o sin Internet."
    exit 1
fi

mkdir -p "$(dirname "$DESTINO")"

git clone --depth 1 --branch "$VERSION" \
    "$URL" "$DESTINO"

cd "$DESTINO/single-node"

sudo install -d /var/log/suricata

sudo docker compose -f generate-indexer-certs.yml \
    run --rm generator

echo
echo "Archivos oficiales y certificados preparados."
echo "Ruta: $DESTINO/single-node"
echo
echo "Antes de iniciar Wazuh:"
echo "1. Configurar credenciales propias."
echo "2. Integrar el volumen /var/log/suricata."
echo "3. Configurar Syslog UDP 514."
echo "4. Configurar Dashboard en puerto 8443."
echo "5. Revisar puertos y acceso a la red."
echo "6. Ejecutar docker compose up -d."
