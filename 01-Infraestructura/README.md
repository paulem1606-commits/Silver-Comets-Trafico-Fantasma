# Infraestructura — Silver Comets

**Reto 3 — Tráfico fantasma | Atlántico Logistics**  
Responsables: equipo Silver Comets. Configuración de red: Luis Menacho.

## 1. Arquitectura física y virtual

El laboratorio utiliza dos laptops conectadas por Ethernet para la LAN. FortiGate, Kali y Windows Server se ejecutan en el equipo de Luis; Ubuntu SOC en el de Paulette. La WAN es una red NAT de VMware, no Internet público.

```mermaid
flowchart TD
    K["Kali · 192.168.158.128"] --> W["VMnet8 · NAT"]
    W --> F["FortiGate · port1 .130"]
    F --> L["port2 · 10.10.0.1 · VMnet2 Bridged"]
    L --> U["Ubuntu SOC · 10.10.0.20"]
    F --> D["port3 · 172.16.10.1 · VMnet3 Host-only"]
    D --> S["Windows Server IIS · 172.16.10.10"]
    F -. "Syslog UDP 514" .-> U
```

## 2. Redes VMware

| Red | Tipo | Subred | DHCP |
|---|---|---|---|
| VMnet8 | NAT | 192.168.158.0/24 | VMware |
| VMnet2 | Bridged a Ethernet físico Realtek | 10.10.0.0/24 | FortiGate |
| VMnet3 | Host-only | 172.16.10.0/24 | Deshabilitado en VMware |

En VMware Workstation, abrir **Edit → Virtual Network Editor → Change Settings**. Configurar VMnet8 como NAT; VMnet2 como puente a la interfaz Ethernet dedicada que conecta los equipos; y VMnet3 como Host-only, con adaptador virtual del host habilitado y DHCP VMware desactivado. No puentear la red de pruebas hacia una red de producción.

En **VM → Settings → Hardware**, asociar los tres adaptadores FortiGate a VMnet8, VMnet2 y VMnet3 respectivamente. Kali utiliza solo VMnet8; Windows Server solo VMnet3. Ubuntu SOC utiliza el puente Ethernet dedicado en el segundo equipo. Los identificadores VMnet de ese segundo equipo pueden diferir.

![Redes virtuales VMware](../07-Evidencias/01-VMware-Redes.png)

## 3. Direccionamiento

| Equipo | Interfaz | IP/máscara | Gateway |
|---|---|---|---|
| FortiGate | port1 WAN | 192.168.158.130/24 (DHCP observado) | 192.168.158.2 |
| FortiGate | port2 LAN | 10.10.0.1/24 | — |
| FortiGate | port3 DMZ | 172.16.10.1/24 | — |
| Kali | eth0 WAN | 192.168.158.128/24 (DHCP observado) | 192.168.158.2 |
| Ubuntu SOC | ens33 LAN | 10.10.0.20/24 | 10.10.0.1 |
| Windows Server | Ethernet0 DMZ | 172.16.10.10/24 | 172.16.10.1 |

DHCP LAN FortiGate: 10.10.0.100–10.10.0.200, DNS 1.1.1.1 y 8.8.8.8. Las direcciones WAN pueden variar con DHCP; comprobarlas antes de configurar objetos y rutas. El direccionamiento LAN efectivo difiere del de referencia del enunciado (10.10.10.0/24).

## 4. Recursos y reproducción

FortiGate VM64: FortiOS 7.4.12 build 2902, 1 vCPU, 2 GB RAM y discos virtuales de 2 y 30 GB. Windows Server 2022 reutilizado: 2 vCPU, 4 GB RAM, disco 45 GB. Obtener imágenes y licencias legalmente. Consultar los requisitos del SOC en su manual independiente.

### Incidencia de interfaces virtuales

El tercer adaptador E1000 se enumeraba antes de los VMXNET3, provocando intercambio de puertos y pérdida de DHCP WAN. Se apagó FortiGate, cerró VMware, respaldó el VMX y cambió únicamente el tercer adaptador a VMXNET3, retirando su asignación manual `pciSlotNumber = "32"` para que VMware reasignara el slot. Se comprobó que port1, port2 y port3 recuperaron su correspondencia y que las direcciones sobrevivieron a reinicios y apagado completo. Esta corrección es específica de la incidencia observada: no editar un VMX funcional sin necesidad. No se distribuye el VMX original.

## 5. Segmentación y observabilidad

FortiGate controla el tráfico entre las zonas. Suricata observa tráfico visible desde Ubuntu; Wazuh recibe eventos IDS y Syslog del firewall, y aplica respuesta activa en el equipo configurado. El IPS NFQUEUE del SOC se limita a la prueba seleccionada; no representa cobertura inline global. IIS reside en la DMZ. Kali permanece solo en WAN en la topología final.

- [FortiGate y políticas](../02-FortiGate/README.md)
- [Ubuntu SOC](../03-Ubuntu-SOC/README.md)
- [Windows Server DMZ](../04-Windows-Server/README.md)
- [Kali y rutas](../05-Kali-Linux/README.md)
- [Evidencias](../07-Evidencias/)

**Alcance:** arquitectura académica controlada, no diseño de producción. La reproducción integral en una instalación nueva no ha sido certificada.
