# Manual de instalacion - Ubuntu SOC

## Advertencia

Ejecutar los pasos exclusivamente en una VM nueva
y dentro de una red de laboratorio autorizada.

## 1. Preparar Ubuntu

Instalar Ubuntu 24.04 LTS y configurar:

- IP: 10.10.0.20/24
- Gateway: 10.10.0.1
- Interfaz: ens33
- Zona horaria: America/Panama

Instalar Docker, Docker Compose, Git y Python 3.
Disponer de Internet para las descargas iniciales.

Comprobar vm.max_map_count >= 262144.

## 2. Preparar Wazuh

Desde la raiz del repositorio:

```bash
bash 03-Ubuntu-SOC/scripts/01-requisitos.sh
bash 03-Ubuntu-SOC/scripts/02-instalar-wazuh.sh --instalar
bash 03-Ubuntu-SOC/scripts/04-integraciones.sh --preparar
```

Configurar credenciales propias siguiendo la guia:

https://documentation.wazuh.com/current/deployment-options/docker/changing-default-password.html

Mantener el entorno aislado durante la configuracion.
No reutilizar las credenciales del laboratorio original.

Iniciar Wazuh:

```bash
cd ~/silver-comets-runtime/wazuh-docker/single-node

sudo docker compose \
-f docker-compose.yml \
-f compose.integracion.yml config --quiet

sudo docker compose \
-f docker-compose.yml \
-f compose.integracion.yml up -d
```

Dashboard: https://10.10.0.20:8443

Verificar puertos 1514/TCP, 1515/TCP y 514/UDP.

## 3. Instalar Suricata IDS

Volver a la raiz del repositorio:

```bash
bash 03-Ubuntu-SOC/scripts/03-instalar-suricata.sh --instalar
```

El instalador descarga ET Open y valida las firmas.

Las reglas ET Open pueden cambiar con el tiempo.
Las firmas propias se conservan en el repositorio.

## 4. Instalar el agente Ubuntu

Agregar el repositorio APT oficial de Wazuh:

https://documentation.wazuh.com/current/installation-guide/wazuh-agent/wazuh-agent-package-linux.html

Una vez agregado:

```bash
sudo env WAZUH_MANAGER=10.10.0.20 \
WAZUH_AGENT_NAME=Ubuntu-SOC \
apt-get install wazuh-agent=4.14.8-1

sudo systemctl daemon-reload
sudo systemctl enable --now wazuh-agent
sudo apt-mark hold wazuh-agent
```

Consultar el ID asignado:

```bash
sudo docker exec single-node-wazuh.manager-1 \
/var/ossec/bin/agent_control -l
```

Confirmar que Ubuntu-SOC aparece activo.

## 5. Incorporar reglas personalizadas

Desde la raiz del repositorio:

```bash
M=single-node-wazuh.manager-1

for archivo in 03-Ubuntu-SOC/wazuh/silver_comets_*.xml; do
    sudo docker cp "$archivo" \
    "$M:/var/ossec/etc/rules/"
done
```

Validar las reglas:

```bash
sudo docker exec "$M" /var/ossec/bin/wazuh-analysisd -t
```

No reiniciar el Manager si aparecen errores.

## 6. Configurar Active Response

Instalar el script en el agente nativo Ubuntu:

```bash
sudo install -o root -g wazuh -m 750 \
03-Ubuntu-SOC/active-response/silver-block.py \
/var/ossec/active-response/bin/silver-block.py
```

Consultar:

03-Ubuntu-SOC/wazuh/integraciones.xml.example

Agregar exclusivamente los bloques command y
active-response a la configuracion del Manager.

Sustituir REEMPLAZAR_ID_AGENTE por el ID real.

Conservar Syslog y EVE JSON sin duplicarlos.

Actualizar tanto el archivo persistente:

~/silver-comets-runtime/wazuh-docker/single-node/config/wazuh_cluster/wazuh_manager.conf

como la configuracion activa del contenedor:

/var/ossec/etc/ossec.conf

Crear respaldos antes de editar.

Validar con wazuh-analysisd -t y wazuh-execd -t.

Si las validaciones son correctas, reiniciar
el Manager de la nueva instalacion.

Las reglas 100110 y 100112 activan el bloqueo.
El tiempo configurado es de 60 segundos.

## 7. Preparar IPS

Desde la raiz del repositorio:

```bash
bash 03-Ubuntu-SOC/scripts/05-configurar-ips.sh --instalar
```

Comprobar el funcionamiento del contenedor y
la disponibilidad de NFQUEUE 42.

Consultar el script 08-control-ips.sh para
activar y restaurar la prueba temporal.

Realizar pruebas exclusivamente desde el equipo
Kali autorizado del laboratorio.

La opcion queue-bypass funciona en modo fail-open.

## 8. Validar

```bash
bash 03-Ubuntu-SOC/scripts/06-validar.sh
```

Comprobar:

- Contenedores activos.
- Agente registrado.
- Recepcion Syslog.
- Alertas Suricata en Wazuh.
- Respuesta automatica y recuperacion.
- Bloqueo IPS y restauracion.
- Registros de FortiGate.
- Aislamiento de la DMZ.

## Consideraciones

Las reglas 1000101 y 1000102 corresponden
a la topologia LAN utilizada inicialmente.

La regla 1000106 corresponde a la prueba WAN.

Para reproducir las pruebas historicas LAN
debe utilizarse un escenario aislado equivalente.

No conectar Kali directamente a la LAN final.

Los instaladores corresponden a una propuesta
de reproduccion basada en el entorno funcional.
La instalacion integral en una VM limpia
todavia requiere validacion.

