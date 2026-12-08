# Infraestructura - Silver Comets

## Redes VMware

- VMnet8: WAN - NAT
- VMnet2: LAN
- VMnet3: DMZ

## Direccionamiento

| Equipo | Interfaz | IP |
|---|---|---|
| Kali Linux | WAN | 192.168.158.128 |
| FortiGate | port1 | 192.168.158.130 |
| FortiGate | port2 | 10.10.0.1 |
| FortiGate | port3 | 172.16.10.1 |
| Ubuntu SOC | ens33 | 10.10.0.20 |
| Windows Server | DMZ | 172.16.10.10 |

## Segmentacion

FortiGate controla la comunicacion entre WAN,
LAN y DMZ.

Ubuntu aloja Wazuh, Suricata IDS, Suricata IPS
y el agente encargado de Active Response.

Windows Server aloja el servicio web IIS.

Kali permanece conectado exclusivamente a WAN
en la topologia final.

## Consideraciones

Las direcciones WAN dependen de la red VMware.
No conectar el laboratorio directamente a una
red de produccion.
