#!/usr/bin/env bash

echo "======================================"
echo " SILVER COMETS - REQUISITOS DEL SOC"
echo "======================================"

echo
echo "Sistema operativo:"
grep PRETTY_NAME /etc/os-release

echo
echo "Procesadores:"
nproc

echo
echo "Memoria disponible:"
free -h

echo
echo "Almacenamiento:"
df -h /

echo
echo "Herramientas necesarias:"

for herramienta in docker git python3 ip iptables curl; do
    if command -v "$herramienta" >/dev/null 2>&1; then
        echo "[OK] $herramienta"
    else
        echo "[FALTA] $herramienta"
    fi
done

echo
docker --version
docker compose version
python3 --version

echo
echo "Configuracion del kernel:"
sysctl vm.max_map_count

echo
echo "Interfaces de red:"
ip -br addr

echo
echo "Contenedores existentes:"
sudo docker ps

echo
echo "Verificacion terminada."
echo "No se modificaron servicios ni configuraciones."
