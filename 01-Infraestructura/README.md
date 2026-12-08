# Infraestructura de red

**Silver Comets · Atlántico Logistics · Reto 3: Tráfico Fantasma**  
**Configuración de red:** Luis Menacho

## Arquitectura

El laboratorio se distribuye entre dos equipos físicos conectados mediante Ethernet. FortiGate, Kali Linux y Windows Server se ejecutan en el primer equipo; Ubuntu SOC, en el segundo. FortiGate enruta y controla las comunicaciones entre las tres zonas de seguridad.

```mermaid
flowchart TD
    K["Kali Linux · 192.168.158.128"] --> W["VMnet8 · NAT"]
    W --> F["FortiGate · port1: 192.168.158.130"]
    F --> L["port2 · VMnet2 · 10.10.0.1"]
    L --> U["Ubuntu SOC · 10.10.0.20"]
    F --> D["port3 · VMnet3 · 172.16.10.1"]
    D --> S["Windows Server IIS · 172.16.10.10"]
    F -.->|Syslog UDP 514| U
```

## Redes virtuales

| Red | Modo VMware | Subred | DHCP |
|---|---|---|---|
| VMnet8 | NAT | `192.168.158.0/24` | VMware |
| VMnet2 | Bridged, Ethernet dedicado | `10.10.0.0/24` | FortiGate |
| VMnet3 | Host-only | `172.16.10.0/24` | Deshabilitado |

**Configuración:** en VMware Workstation, abrir **Edit → Virtual Network Editor → Change Settings**. Asignar VMnet2 al adaptador Ethernet físico dedicado (Realtek en el equipo utilizado). En VMnet3, mantener habilitado el adaptador virtual del anfitrión y desactivar el DHCP de VMware. Asociar los adaptadores de cada VM desde **VM → Settings → Hardware**.

![Redes virtuales del laboratorio](../07-Evidencias/01-VMware-Redes.png)

## Direccionamiento IPv4

| Equipo | Interfaz | Dirección | Gateway |
|---|---|---|---|
| FortiGate | port1 / WAN | `192.168.158.130/24` (DHCP) | `192.168.158.2` |
| FortiGate | port2 / LAN | `10.10.0.1/24` | — |
| FortiGate | port3 / DMZ | `172.16.10.1/24` | — |
| Kali | eth0 | `192.168.158.128/24` (DHCP) | `192.168.158.2` |
| Ubuntu SOC | ens33 | `10.10.0.20/24` | `10.10.0.1` |
| Windows Server | Ethernet0 | `172.16.10.10/24` | `172.16.10.1` |

La LAN dispone de DHCP entre `10.10.0.100` y `10.10.0.200`, con DNS `1.1.1.1` y `8.8.8.8`. Las direcciones WAN dependen de las concesiones DHCP de VMware; al reproducir el laboratorio, comprobarlas y ajustar los objetos del firewall y las rutas de Kali.

## Recursos y distribución

| Componente | Recursos documentados | Conexión |
|---|---|---|
| FortiGate-VM64 7.4.12 | 1 vCPU, 2 GB RAM, discos de 2 y 30 GB | VMnet8, VMnet2, VMnet3 |
| Windows Server 2022 | 2 vCPU, 4 GB RAM, disco de 45 GB | VMnet3 |
| Kali Linux | Estación de pruebas | VMnet8 |
| Ubuntu SOC | Consultar el [manual de Ubuntu](../08-Documentacion/manuales/Instalacion-Ubuntu.md) | Ethernet dedicado |

## Segmentación y observabilidad

La WAN simula una red externa; la LAN aloja el SOC y la DMZ contiene el servicio web IIS. Las políticas de FortiGate controlan el acceso entre zonas. Suricata inspecciona el tráfico visible desde Ubuntu SOC y Wazuh centraliza alertas y registros del firewall.

Durante la incorporación de la tercera interfaz se produjo una reasignación de puertos virtuales. El diagnóstico mediante direcciones MAC y la corrección del tipo de adaptador se describen en [Resolución de incidencia VMware](../02-FortiGate/Troubleshooting.md).

## Documentación relacionada

- [FortiGate: políticas y registros](../02-FortiGate/README.md)
- [Windows Server: servicio web DMZ](../04-Windows-Server/README.md)
- [Kali: rutas y validación](../05-Kali-Linux/README.md)
- [Ubuntu SOC](../03-Ubuntu-SOC/README.md)
- [Evidencias](../07-Evidencias/INDICE-CAPTURAS.md)
