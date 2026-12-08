# FortiGate — firewall perimetral y segmentación

**Responsable:** Luis Menacho  
**Plataforma:** FortiGate-VM64 · FortiOS 7.4.12 build 2902  
**Equipo:** `FGT-LUIS`

## Diseño de seguridad

FortiGate establece tres zonas de seguridad, aplica políticas de acceso y centraliza la trazabilidad del tráfico entre redes. Los eventos del firewall se envían mediante Syslog a Wazuh. La detección de intrusiones y la prevención selectiva se realizan con Suricata en Ubuntu SOC.

## Interfaces y enrutamiento

| Interfaz | Zona | Red VMware | Dirección IPv4 | Modo |
|---|---|---|---|---|
| port1 | WAN | VMnet8 NAT | `192.168.158.130/24` | DHCP |
| port2 | LAN | VMnet2 Bridged | `10.10.0.1/24` | Estática |
| port3 | DMZ | VMnet3 Host-only | `172.16.10.1/24` | Estática |

**Ruta predeterminada:** `0.0.0.0/0` vía `192.168.158.2`, port1. La LAN utiliza DHCP de FortiGate (`10.10.0.100–10.10.0.200`); la DMZ utiliza direccionamiento estático. Consultar el [diseño de red](../01-Infraestructura/README.md) para la configuración de VMware.

![Interfaces WAN, LAN y DMZ](../07-Evidencias/04-FortiGate-Interfaces.png)

![Tabla de enrutamiento IPv4](../07-Evidencias/07-FortiGate-Enrutamiento.png)

## Objetos y políticas

| Objeto | Dirección | Interfaz |
|---|---|---|
| `KALI-WAN` | `192.168.158.128/32` | port1 |
| `UBUNTU-SOC` | `10.10.0.20/32` | port2 |
| `DMZ-WEB-SERVER` | `172.16.10.10/32` | port3 |

| ID | Política | Flujo | Origen → destino | Servicio | Acción | NAT |
|---:|---|---|---|---|---|---|
| 1 | `WAN-TO-DMZ-HTTP` | WAN → DMZ | KALI-WAN → DMZ-WEB-SERVER | HTTP | ACCEPT | No |
| 2 | `LAN-TO-WAN-` | LAN → WAN | all → all | ALL | ACCEPT | Sí |
| 3 | `WAN-TO-LAN-LAB` | WAN → LAN | KALI-WAN → UBUNTU-SOC | PING, SSH | ACCEPT | No |
| 0 | `implicit_deny` | Flujos restantes | — | — | DENY | — |

Las tres políticas explícitas registran el tráfico; la política implícita registra las denegaciones. La política 1 habilita el acceso HTTP a IIS mediante enrutamiento directo. La política 3 permite reproducir tráfico externo autorizado hacia Ubuntu para evaluar la detección y respuesta del SOC. Los demás servicios quedan sujetos a la denegación por defecto.

![Políticas de seguridad e Implicit Deny](../07-Evidencias/05-FortiGate-Politicas.png)

## Implementación y verificación

En FortiOS, **Network → Interfaces** permite configurar las interfaces; **Policy & Objects → Addresses** y **Firewall Policy** permiten definir los objetos y las políticas. Utilizar las direcciones de la tabla anterior. En una instalación nueva, ajustar los objetos al direccionamiento DHCP efectivo. La administración se realiza desde la consola local o la WAN virtual aislada.

Activación del registro de la política implícita:

```text
config log setting
    set fwpolicy-implicit-log enable
end
```

Comandos de consulta de configuración y estado:

```text
get system status
get system interface physical
get router info routing-table all
show firewall address
show firewall policy
show full-configuration log setting
```

## Integración con Wazuh

| Parámetro Syslog | Valor |
|---|---|
| Servidor | `10.10.0.20` |
| IP de origen | `10.10.0.1` |
| Transporte | UDP/514 |
| Facility | `local7` |
| Formato | `default` |

```text
config log syslogd setting
    set status enable
    set server "10.10.0.20"
    set mode udp
    set port 514
    set source-ip "10.10.0.1"
    set facility local7
    set format default
end
```

La conectividad hacia el SOC se verificó con ICMP (5/5 respuestas); Wazuh recibió y decodificó eventos de FortiGate. La sincronización NTP se comprobó mediante `diagnose sys ntp status` (estado `synchronized: yes`, 3 de diciembre). Ambos componentes aportan trazabilidad para el análisis temporal de incidentes.

![Configuración Syslog](../07-Evidencias/06-FortiGate-Syslog.png)

[Eventos FortiGate en Wazuh](../07-Evidencias/Eventos-FortiGate.png) · [Documentación del SOC](../03-Ubuntu-SOC/README.md)

## Validación de controles

| Flujo evaluado | Resultado | Control |
|---|---|---|
| Kali → IIS TCP/80 | HTTP 200 OK | Política 1 |
| Kali → IIS TCP/445 y TCP/3389 | Denegado | Implicit Deny |
| Kali → Ubuntu ICMP y TCP/22 | Permitido en la prueba perimetral | Política 3 |
| Kali → otros puertos TCP de Ubuntu | Denegado | Implicit Deny |
| DMZ → WAN, conexiones iniciadas desde el servidor | Denegado en las pruebas realizadas | Implicit Deny |
| DMZ → Ubuntu ICMP y TCP/22 | Denegado; diez registros visibles (7 de diciembre) | Implicit Deny |

![HTTP permitido y conexiones SMB/RDP denegadas](../07-Evidencias/12-FortiGate-Forward-Traffic.png)

![PING y SSH autorizados en la prueba WAN](../07-Evidencias/19-FortiGate-WAN-LAN-SSH-y-Ping-Aceptados.png)

[Otros puertos TCP denegados](../07-Evidencias/18-FortiGate-WAN-LAN-Ping-y-Scan-Denegado.png) · [Salida DMZ denegada](../07-Evidencias/20-DMZ-Egreso-Implicit-Deny.png)

![Aislamiento DMZ hacia LAN: registros del firewall](../07-Evidencias/DMZ-a-LAN-denegaciones-FortiGate.webp)

## FortiView — análisis de tráfico

En la consulta del 6 de diciembre, FortiView registró 276 sesiones de salida bloqueadas del servidor DMZ, con 0 B contabilizados. La puntuación de amenazas (8,280) corresponde a la clasificación de conexiones bloqueadas, no a un recuento de ataques confirmados. Los registros permiten examinar destinos y decisiones del firewall.

![FortiView: orígenes del tráfico](../07-Evidencias/14-FortiView-Sources.png)

![FortiView: política de denegación aplicada a la DMZ](../07-Evidencias/17-FortiView-DMZ-Policies.png)

[Destinos](../07-Evidencias/15-FortiView-DMZ-Destinos.png) · [Clasificación de eventos](../07-Evidencias/16-FortiView-DMZ-Threats.png)

## Resolución de incidencias

La incorporación de port3 produjo una reasignación de interfaces virtuales y pérdida de DHCP en WAN. Se recuperó la conectividad mediante la identificación de las NIC por MAC, la normalización del controlador virtual y la reasignación del slot PCI.

**[Caso técnico: diagnóstico y recuperación de interfaces VMware](./Troubleshooting.md)**

## Alcance operativo

La WAN es una red NAT de laboratorio, no una exposición a Internet público. La salida LAN → WAN utiliza una política amplia para facilitar las pruebas; en producción se aplicaría un control de egreso granular. El acceso administrativo HTTPS/SSH se restringiría a una red de gestión y el servicio web utilizaría HTTPS. La inspección SSL de FortiGate se mantuvo en `no-inspection`; la función IDS/IPS corresponde al SOC. La reproducción en una instalación completamente nueva requiere una validación adicional.

[Índice de evidencias](../07-Evidencias/INDICE-CAPTURAS.md)
