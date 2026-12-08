# Evidencias y resultados — Silver Comets

Registro de las pruebas de implementación, segmentación, detección y respuesta realizadas en el laboratorio.

| Área | Evidencia principal |
|---|---|
| Infraestructura | [Redes VMware](./01-VMware-Redes.png) · [Interfaces](./04-FortiGate-Interfaces.png) |
| Firewall | [Políticas](./05-FortiGate-Politicas.png) · [Syslog](./06-FortiGate-Syslog.png) |
| DMZ | [IIS](./09-DMZ-Configuracion-IIS.png) · [Acceso selectivo](./12-FortiGate-Forward-Traffic.png) |
| Aislamiento | [DMZ → LAN](./DMZ-a-LAN-denegaciones-FortiGate.webp) · [DMZ → WAN](./20-DMZ-Egreso-Implicit-Deny.png) |
| FortiView | [Sesiones por política](./17-FortiView-DMZ-Policies.png) |
| IDS | [Reconocimiento WAN SSH](./Deteccion-WAN-SSH.webp) · [SMB](./Deteccion-SMB.webp) |
| SIEM | [Eventos Suricata y FortiGate](./Eventos-Suricata-y-FortiGate.png) |
| Respuesta activa | [Bloqueo temporal](./Bloqueo-automatico-WAN.webp) · [Regla DROP](./Regla-DROP-iptables.webp) |
| IPS | [Bloqueos NFQUEUE](./15-bloqueos-NFQUEUE.webp) · [Retiro de la regla](./Retiro-regla-NFQUEUE.webp) |
| PCAP | [Wireshark: reconocimiento](./Wireshark-Nmap.webp) · [Comparación de reglas](./comparacion-final.txt) |
| Diagnóstico | [Incidencia de interfaces VMware](../02-FortiGate/Troubleshooting.md) |

**[Consultar el índice completo de capturas](./INDICE-CAPTURAS.md)**

Los indicadores del proyecto se consolidan en el [README principal](../README.md). Las pruebas se realizaron en un entorno autorizado y los resultados corresponden a sus condiciones de ejecución.
