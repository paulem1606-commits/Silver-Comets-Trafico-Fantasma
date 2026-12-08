# Kali Linux — estación de validación de seguridad

**Responsable:** Luis Menacho

## Configuración de red

Kali simula el origen externo de las pruebas. La topología final utiliza exclusivamente VMnet8 (NAT); las redes LAN y DMZ se alcanzan a través de FortiGate.

| Parámetro | Valor |
|---|---|
| Interfaz | eth0 |
| IPv4 por DHCP | `192.168.158.128/24` |
| Gateway predeterminado | `192.168.158.2` |
| Gateway hacia las redes protegidas | `192.168.158.130` |
| Perfil NetworkManager | `Wired connection 1` |

En VMware, seleccionar **VM → Settings → Network Adapter → VMnet8**. En Kali, consultar `ip -4 -br addr`, `ip route` y `nmcli connection show --active`.

## Enrutamiento persistente

Se configuraron dos rutas específicas mediante NetworkManager, conservando la asignación DHCP y la ruta predeterminada de VMware. Así, el tráfico de prueba hacia ambas zonas atraviesa las políticas del firewall.

```bash
sudo nmcli connection modify "Wired connection 1" +ipv4.routes "10.10.0.0/24 192.168.158.130"
sudo nmcli connection modify "Wired connection 1" +ipv4.routes "172.16.10.0/24 192.168.158.130"
sudo nmcli device reapply eth0
```

Verificar el nombre del perfil y la dirección WAN del firewall antes de agregar rutas en una instalación nueva.

```bash
ip route
nmcli -f ipv4.method,ipv4.routes connection show "Wired connection 1"
ip route get 10.10.0.20
ip route get 172.16.10.10
```

![Direccionamiento y rutas persistentes](../07-Evidencias/08-Kali-Rutas-Permanentes.png)

## Herramientas

| Herramienta | Función |
|---|---|
| `ip`, `nmcli` | Configuración y diagnóstico de red |
| Firefox, `curl` | Verificación del servicio web |
| Netcat | Validación de conectividad TCP |
| Nmap | Reconocimiento controlado para evaluar el IDS |
| Wireshark | Análisis de capturas PCAP del laboratorio |

## Pruebas de acceso a la DMZ

```bash
curl -I --connect-timeout 5 http://172.16.10.10
nc -nvz -w 3 172.16.10.10 445
nc -nvz -w 3 172.16.10.10 3389
```

HTTP devolvió `200 OK`; SMB y RDP agotaron el tiempo de conexión. Los registros de FortiGate confirmaron las decisiones ACCEPT y DENY.

![Resultados de las pruebas desde Kali](../07-Evidencias/11-DMZ-Pruebas-Seguridad.png)

[Registros Forward Traffic](../07-Evidencias/12-FortiGate-Forward-Traffic.png)

## Validación WAN → LAN

La política `WAN-TO-LAN-LAB` habilita ICMP y SSH exclusivamente entre Kali y Ubuntu SOC. Durante la prueba perimetral, los servicios autorizados atravesaron FortiGate y otros puertos TCP quedaron bloqueados. La prueba de reconocimiento SSH permitió evaluar la detección y respuesta del SOC ante tráfico que había superado el perímetro autorizado.

![PING autorizado y otros puertos TCP denegados](../07-Evidencias/18-FortiGate-WAN-LAN-Ping-y-Scan-Denegado.png)

[Sesiones PING y SSH autorizadas](../07-Evidencias/19-FortiGate-WAN-LAN-SSH-y-Ping-Aceptados.png) · [Detección WAN SSH en Suricata](../07-Evidencias/Deteccion-WAN-SSH.webp)

Las pruebas iniciales de reconocimiento LAN y las pruebas WAN finales corresponden a topologías y momentos distintos. El alcance de la validación es detección de actividad simulada y respuesta defensiva, no una explotación del firewall ni una toma de control de Ubuntu.

Todas las pruebas se limitaron al entorno autorizado de Silver Comets.

[Arquitectura](../01-Infraestructura/README.md) · [Políticas FortiGate](../02-FortiGate/README.md) · [Ubuntu SOC](../03-Ubuntu-SOC/README.md)
