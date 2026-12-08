# Manual de configuración — VMware Workstation

**Silver Comets · Tráfico Fantasma · Atlántico Logistics**  
**Responsable de infraestructura:** Luis Menacho  
**Entorno de referencia:** diciembre de 2026

## 1. Objetivo y prerrequisitos

Preparar una red virtual de tres zonas sobre dos equipos físicos Windows conectados mediante Ethernet dedicado. El primer equipo aloja FortiGate, Kali y Windows Server; el segundo aloja Ubuntu SOC. Utilizar VMware Workstation, imágenes oficiales de los sistemas y permisos administrativos en los anfitriones. Reservar recursos suficientes para cada VM; con 16 GB de RAM en el primer equipo conviene evitar ejecutar máquinas ajenas al laboratorio.

| VM | vCPU | RAM | Almacenamiento de referencia |
|---|---:|---:|---|
| FortiGate-VM64 | 1 | 2 GB | Discos de 2 y 30 GB |
| Windows Server 2022 | 2 | 4 GB | 45 GB |
| Kali Linux | Según imagen y recursos | Según imagen y recursos | Según imagen |
| Ubuntu SOC | 4 (referencia) | 8 GB (referencia) | 50 GB (referencia) |

## 2. Topología

```mermaid
flowchart LR
    K[Kali] --- W[VMnet8 NAT]
    W --- F[FortiGate]
    F --- L[VMnet2 puente Ethernet]
    L --- U[Ubuntu SOC]
    F --- D[VMnet3 Host-only]
    D --- S[Windows Server IIS]
```

| Red | Modo | Subred | DHCP |
|---|---|---|---|
| VMnet8 | NAT | 192.168.158.0/24 | VMware |
| VMnet2 | Bridged, NIC Ethernet dedicada | 10.10.0.0/24 | FortiGate |
| VMnet3 | Host-only | 172.16.10.0/24 | Desactivado |

## 3. Crear las redes virtuales

En el anfitrión de FortiGate, abrir **Edit → Virtual Network Editor → Change Settings**. Antes de editar una red existente, verificar que no sea utilizada por otro laboratorio.

### VMnet8 — WAN

1. Seleccionar VMnet8 y el modo **NAT**.
2. Configurar la subred `192.168.158.0` y máscara `255.255.255.0`.
3. Mantener habilitados el adaptador virtual del anfitrión y el servicio DHCP de VMware.
4. En **NAT Settings**, verificar el gateway `192.168.158.2`. En **DHCP Settings**, comprobar el rango de asignación. En el entorno original fue `.128–.254`.
5. Aplicar los cambios. Mantener desactivado cualquier reenvío de puertos que no sea necesario.

### VMnet2 — LAN

1. Seleccionar **Add Network** y elegir VMnet2 si aún no existe.
2. Seleccionar **Bridged** y elegir explícitamente la NIC Ethernet física dedicada (Realtek PCIe GbE en el anfitrión original).
3. Conectar ambos equipos físicos mediante Ethernet. No conectar este segmento a la red doméstica o institucional.
4. En el segundo anfitrión, configurar un puente VMware hacia su propia NIC Ethernet dedicada y asociar Ubuntu SOC a ese puente. El número de VMnet en el segundo anfitrión puede diferir.
5. Mantener el acceso a Internet de los anfitriones por su conexión habitual, sin habilitar Internet Connection Sharing ni un puente Windows entre Ethernet y Wi-Fi.

El servidor DHCP de la LAN será FortiGate. El SOC utilizará `10.10.0.20/24`, fuera del pool dinámico.

### VMnet3 — DMZ

1. Crear VMnet3 con el modo **Host-only**.
2. Configurar la subred `172.16.10.0` y máscara `255.255.255.0`.
3. Mantener **Connect a host virtual adapter to this network** habilitado y desmarcar **Use local DHCP service to distribute IP address to VMs**.
4. Aplicar los cambios. Comprobar que el adaptador del anfitrión no utiliza las IP reservadas `.1` o `.10` y que no existe un puente hacia otras redes.

En el entorno original, mantener el adaptador virtual del anfitrión permitió conservar VMnet3 en el editor; la red host-only incluye al anfitrión y no constituye aislamiento frente a este.

![Configuración de las redes VMware](../../07-Evidencias/01-VMware-Redes.png)

## 4. Asociar las máquinas virtuales

Con las VMs apagadas, abrir **VM → Settings → Hardware → Network Adapter → Custom: Specific virtual network**. Agregar adaptadores mediante **Add → Network Adapter** cuando corresponda. Activar **Connect at power on**.

| VM | Adaptador / función | Red |
|---|---|---|
| FortiGate | NIC 1 / WAN | VMnet8 |
| FortiGate | NIC 2 / LAN | VMnet2 |
| FortiGate | NIC 3 / DMZ | VMnet3 |
| Kali | Única NIC activa | VMnet8 |
| Windows Server | Única NIC activa | VMnet3 |
| Ubuntu SOC | LAN | Puente Ethernet dedicado del segundo anfitrión |

Para FortiGate, utilizar adaptadores VMXNET3 compatibles con la imagen. Comprobar la correspondencia real entre redes y puertos mediante las MAC, no solamente por la posición de los adaptadores en la interfaz de VMware.

## 5. Encendido y verificación

Encender FortiGate antes de los clientes. Configurar sus interfaces y políticas con el [manual de FortiGate](Instalacion-FortiGate.md). A continuación, configurar los endpoints según sus manuales.

En FortiGate, ejecutar desde la consola:

```text
get system interface physical
get router info routing-table all
```

El objetivo es identificar port1 en VMnet8 con DHCP, port2 en `10.10.0.1/24` y port3 en `172.16.10.1/24`. Las direcciones WAN dependen de las concesiones DHCP.

![Interfaces operativas](../../07-Evidencias/04-FortiGate-Interfaces.png)

## 6. Diagnóstico y recuperación

Si una NIC obtiene una IP inesperada o pierde DHCP, revisar primero su red VMware, estado Connected y asociación por MAC. La incorporación de una NIC E1000 provocó una reasignación de puertos en el laboratorio original; el diagnóstico, respaldo y corrección del VMX se documentan en el [caso técnico de resolución de incidencias](../../02-FortiGate/Troubleshooting.md). Aplicar esa corrección únicamente si se identifica la misma incidencia y con la VM apagada.

## 7. Continuidad del despliegue

- [FortiGate](Instalacion-FortiGate.md)
- [Ubuntu SOC](Instalacion-Ubuntu.md)
- [Windows Server e IIS](Instalacion-Windows-Server.md)
- [Kali Linux](Configuracion-Kali.md)
- [Arquitectura y direccionamiento](../../01-Infraestructura/README.md)

**Referencia:** [Broadcom — Virtual Network Editor](https://knowledge.broadcom.com/external/article?legacyId=1018697).

**Validación:** topología operativa en el laboratorio original; procedimiento de reconstrucción pendiente de una ejecución integral en un entorno nuevo.
