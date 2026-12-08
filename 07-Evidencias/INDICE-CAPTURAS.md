# Índice de capturas recuperadas — Silver Comets

Selección de capturas originales del laboratorio y de los archivos compartidos por el equipo. Los archivos conservan sus píxeles originales; algunas capturas adicionales se renombraron para identificarlas por su contenido. No se generaron capturas ficticias.

## Uso
Todas las imágenes están almacenadas directamente en la raíz de `07-Evidencias/` (no en subcarpetas). Los enlaces de este índice apuntan a esos archivos. Al actualizar GitHub, conservar `README.md`, `comparacion-final.txt` y el resto de las capturas existentes.

Mantener privado el repositorio hasta revisar las capturas a tamaño completo: pueden mostrar nombres de usuario, IP privadas y pestañas del navegador. Se omitieron algunas capturas con números de serie visibles, tráfico personal o pantallas de errores.

Las etapas LAN históricas y WAN/DMZ final tienen direccionamientos distintos. Los registros de cada prueba no deben sumarse como si fueran una sola ejecución.

## 01-Infraestructura

- [Sincronizacion-horaria](./Sincronizacion-horaria.png): Configuración y validación de Suricata nativo en la etapa inicial; zona horaria America/Panama y sincronización activa.
- [01-VMware-Redes](./01-VMware-Redes.png): Redes VMware configuradas; VMnet8 NAT, VMnet2 y VMnet3 según la captura.
- [04-FortiGate-Interfaces](./04-FortiGate-Interfaces.png): Interfaces WAN, LAN y DMZ y direccionamiento.
- [07-FortiGate-Enrutamiento](./07-FortiGate-Enrutamiento.png): Tabla de rutas de FortiGate.
- [08-Kali-Rutas-Permanentes](./08-Kali-Rutas-Permanentes.png): Rutas hacia LAN y DMZ mediante FortiGate y configuración persistente visible.

## 02-Suricata-IDS

- [Deteccion-Nmap-Docker](./Deteccion-Nmap-Docker.webp): Alertas SILVER COMETS NMAP SCAN en fast.log, prueba LAN histórica del 2 de diciembre.
- [Deteccion-SMB](./Deteccion-SMB.webp): Alerta SMB ATTEMPT hacia el puerto 445; también aparecen registros de bloqueo y desactivación del IDS nativo tras la migración.
- [Deteccion-WAN-SSH](./Deteccion-WAN-SSH.webp): Alerta WAN SSH RECON, SID 1000106, desde Kali WAN hacia Ubuntu, 3 de diciembre.

## 03-Wazuh

- [Eventos-FortiGate](./Eventos-FortiGate.png): Eventos de FortiGate visibles en Threat Hunting durante la integración inicial del 25 de noviembre.
- [Eventos-Suricata-y-FortiGate](./Eventos-Suricata-y-FortiGate.png): Alertas de ambos orígenes visibles en Wazuh; no implica por sí sola correlación automática.
- [Alertas-IDS-y-Active-Response](./Alertas-IDS-y-Active-Response.webp): Alertas de Suricata y reglas de respuesta automática en el panel del 2 de diciembre.
- [Validacion-decoder-y-regla-FortiGate](./Validacion-decoder-y-regla-FortiGate.webp): Prueba de decodificación y coincidencia de la regla 100111 mediante logtest.
- [40-alertas-FortiGate](./40-alertas-FortiGate.webp): 40 alertas de denegación mediante regla 100111, en la consulta del 3 de diciembre.
- [Eventos-WAN-SSH](./Eventos-WAN-SSH.webp): Vista de alertas WAN SSH de FortiGate y Suricata; la coincidencia por sesión requiere análisis adicional.
- [4-alertas-Active-Response-WAN](./4-alertas-Active-Response-WAN.webp): Cuatro alertas de la regla 100112 en Wazuh; no equivale necesariamente a cuatro bloqueos ejecutados.

## 04-Active-Response

- [Bloqueo-automatico-WAN](./Bloqueo-automatico-WAN.webp): Registro de bloqueo de 192.168.158.128 el 3 de diciembre a las 11:46:54.
- [Regla-DROP-iptables](./Regla-DROP-iptables.webp): Regla temporal SILVER-COMETS con 3 paquetes y 180 bytes contabilizados.
- [Bloqueo-LAN-historico](./Bloqueo-LAN-historico.webp): Registro de bloqueo de la IP 10.10.0.101 en la prueba histórica del 1 de diciembre.
- [INPUT-tras-recuperacion-LAN](./INPUT-tras-recuperacion-LAN.webp): Consulta de la cadena INPUT sin la regla temporal, en la etapa LAN histórica.

## 05-PCAP

- [Wireshark-Nmap](./Wireshark-Nmap.webp): Tráfico TCP SYN de reconocimiento en prueba-02-docker.pcap, captura de 4724 paquetes.
- [Wireshark-SMB](./Wireshark-SMB.webp): Tráfico TCP hacia el puerto SMB 445 del servidor histórico.
- [Wireshark-DNS](./Wireshark-DNS.webp): Consulta y respuesta DNS relativas al dominio ficticio de prueba.
- [Wireshark-HTTP](./Wireshark-HTTP.webp): Solicitud HTTP capturada durante la prueba de beacon; una sola solicitud en esta captura no demuestra periodicidad.
- [Wireshark-ICMP](./Wireshark-ICMP.webp): Tráfico ICMP de la prueba LAN en Wireshark.

## 06-Suricata-IPS

- [Retiro-regla-NFQUEUE](./Retiro-regla-NFQUEUE.webp): Retiro de la regla temporal de NFQUEUE y consulta de INPUT sin reglas.
- [15-bloqueos-NFQUEUE](./15-bloqueos-NFQUEUE.webp): Menú IPS: contenedor activo, firma 1000190, cola 42, 15 acciones blocked e INPUT sin reglas temporales. No indica IPS activo sobre toda la red.

## 07-FortiGate, WAN/LAN y DMZ

- [DMZ-a-LAN-prueba-Windows](./DMZ-a-LAN-prueba-Windows.webp): Desde 172.16.10.10 hacia 10.10.0.20: pérdida ICMP del 100% y fallo TCP 22.
- [DMZ-a-LAN-denegaciones-FortiGate](./DMZ-a-LAN-denegaciones-FortiGate.webp): Diez registros visibles de Implicit Deny (5 PING y 5 SSH), del 7 de diciembre.
- [18-FortiGate-WAN-LAN-Ping-y-Scan-Denegado](./18-FortiGate-WAN-LAN-Ping-y-Scan-Denegado.png): Desde Kali (`192.168.158.128`) hacia Ubuntu (`10.10.0.20`), PING aceptado por `WAN-TO-LAN-LAB (3)` y varios intentos TCP denegados por `Implicit Deny`, el 3 de diciembre.
- [19-FortiGate-WAN-LAN-SSH-y-Ping-Aceptados](./19-FortiGate-WAN-LAN-SSH-y-Ping-Aceptados.png): Registros de PING y SSH aceptados por `WAN-TO-LAN-LAB (3)` desde Kali hacia Ubuntu, el 3 de diciembre.
- [20-DMZ-Egreso-Implicit-Deny](./20-DMZ-Egreso-Implicit-Deny.png): Intentos de salida desde Windows Server (`172.16.10.10`) hacia destinos externos, DNS y PING registrados como `Deny / Implicit Deny`, el 6 de diciembre. La etiqueta `SVC-WAZUH-AGENT` aparece en algunos registros, pero no confirma una integración del agente con el SOC actual.

- [05-FortiGate-Politicas](./05-FortiGate-Politicas.png): Políticas del firewall de la topología final.
- [06-FortiGate-Syslog](./06-FortiGate-Syslog.png): Syslog UDP 514 hacia Ubuntu SOC.
- [09-DMZ-Configuracion-IIS](./09-DMZ-Configuracion-IIS.png): Direccionamiento y servicio IIS activo; HTTP 200 local.
- [10-DMZ-Web-Desde-Kali](./10-DMZ-Web-Desde-Kali.png): Página IIS accesible desde Kali WAN.
- [11-DMZ-Pruebas-Seguridad](./11-DMZ-Pruebas-Seguridad.png): HTTP 200 y conexiones SMB/RDP fallidas desde Kali WAN.
- [12-FortiGate-Forward-Traffic](./12-FortiGate-Forward-Traffic.png): Registros de HTTP permitido y SMB/RDP denegados.
- [13-DMZ-Salida-Bloqueada](./13-DMZ-Salida-Bloqueada.png): Pruebas de salida DMZ hacia WAN y puerta de enlace LAN. No sustituye la prueba directa DMZ a Ubuntu.
- [14-FortiView-Sources](./14-FortiView-Sources.png): Vista de origen de FortiView con 262 sesiones en ese momento.
- [15-FortiView-DMZ-Destinos](./15-FortiView-DMZ-Destinos.png): Vista posterior con 276 sesiones y 0 B; no son 276 ataques confirmados.
- [16-FortiView-DMZ-Threats](./16-FortiView-DMZ-Threats.png): Categoría de conexiones bloqueadas en FortiView.
- [17-FortiView-DMZ-Policies](./17-FortiView-DMZ-Policies.png): Sesiones registradas mediante Implicit Deny en FortiView.

## 08-Demostracion

- [Menu-reglas-MITRE](./Menu-reglas-MITRE.webp): Opción de consulta de reglas y metadatos MITRE en menú original.
- [Repositorio-primer-commit](./Repositorio-primer-commit.webp): Primer commit y estructura de ocho secciones en GitHub.
- [Indice-evidencias-GitHub](./Indice-evidencias-GitHub.webp): Índice de evidencias renderizado en GitHub.

## Evidencia pendiente de incorporar

- Salida original de correlación por sesión y cálculo de métricas, si se conserva en los registros históricos. Las vistas de alertas de Wazuh demuestran recepción, no una correlación nativa automática.
- Capturas adicionales de antes/durante/después del IPS, si están disponibles; la evidencia recuperada confirma 15 acciones blocked y retiro de la regla temporal.
- Captura específica de la comparación A/B (ya existe comparacion-final.txt en GitHub).
- Validación de una instalación integral en VM limpia, aún no realizada.

El paquete no incluye PCAP sin revisar, credenciales, archivos de configuración completos ni registros brutos.
