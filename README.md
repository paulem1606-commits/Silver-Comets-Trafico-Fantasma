<div align="center">

# ☄️ SILVER COMETS

### RETO 3 — TRÁFICO FANTASMA

**Atlántico Logistics | Colón, Panamá**

![Wazuh](https://img.shields.io/badge/Wazuh-4.14.8-005571?style=for-the-badge)
![Suricata](https://img.shields.io/badge/Suricata-7.0.3-EF7B00?style=for-the-badge)
![FortiGate](https://img.shields.io/badge/FortiGate-7.4.12-D71920?style=for-the-badge)
![Docker](https://img.shields.io/badge/Docker-29.1.3-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04_LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Windows Server](https://img.shields.io/badge/Windows_Server-2022-0078D4?style=for-the-badge)
![VMware](https://img.shields.io/badge/VMware-Workstation-607078?style=for-the-badge)

**PROYECTO FINAL DE CIBERSEGURIDAD**

Instituto Técnico Superior Especializado (ITSE)  
Escuela de Innovación Digital  
2026

</div>

---

## 📌 Sobre el proyecto

Silver Comets es un laboratorio académico de ciberseguridad desarrollado para responder al escenario de Tráfico Fantasma en la empresa ficticia Atlántico Logistics, ubicada en Colón, Panamá.

El proyecto integra diferentes mecanismos de seguridad para detectar, analizar y responder ante actividades sospechosas, incluyendo reconocimiento de red, intentos de movimiento lateral y comunicaciones de comando y control (C2).

La arquitectura combina segmentación WAN/LAN/DMZ, control de acceso por servicio, detección de intrusiones, correlación de eventos y contención automática. El repositorio reúne configuraciones, scripts, manuales de implementación y evidencias de validación.

**Pregunta esencial:** ¿Cómo detectar y contener actividad maliciosa dentro de una red cuando el tráfico ya ha atravesado el firewall perimetral?

## 🎯 Objetivos

- Implementar Suricata IDS con reglas ET Open.
- Desarrollar firmas personalizadas de detección.
- Centralizar eventos mediante Wazuh.
- Correlacionar registros de FortiGate y Suricata.
- Implementar mecanismos de respuesta automática.
- Analizar tráfico mediante capturas PCAP.
- Validar mecanismos de prevención IPS.
- Implementar segmentación mediante una DMZ.

---

## 🌐 Arquitectura del laboratorio

```mermaid
flowchart TD
    K["Kali Linux<br/>192.168.158.128"]
    W["WAN - VMnet8 NAT<br/>192.168.158.0/24"]
    F["FortiGate 7.4.12<br/>192.168.158.130"]
    L["LAN - VMnet2 Bridged<br/>10.10.0.0/24"]
    D["DMZ - VMnet3 Host-only<br/>172.16.10.0/24"]
    U["Ubuntu SOC<br/>10.10.0.20"]
    WS["Windows Server 2022<br/>172.16.10.10"]
    S["Suricata IDS"]
    SI["Wazuh SIEM"]
    AR["Active Response"]
    IPS["Suricata IPS / NFQUEUE"]
    IIS["Servidor web IIS"]

    K --> W --> F
    F --> L --> U
    F --> D --> WS
    U --- S
    U --- SI
    U --- IPS
    S -->|EVE JSON| SI
    F -.->|Syslog UDP 514| SI
    SI --> AR
    WS --> IIS

    classDef firewall fill:#7f1d1d,color:#fff,stroke:#ef4444
    classDef soc fill:#172554,color:#fff,stroke:#60a5fa
    classDef dmz fill:#064e3b,color:#fff,stroke:#34d399
    classDef wan fill:#334155,color:#fff,stroke:#94a3b8

    class F firewall
    class U,S,SI,AR,IPS,L soc
    class D,WS,IIS dmz
    class K,W wan
```

### Direccionamiento IP

| Equipo | Interfaz | Dirección IP |
|---|---|---|
| Kali Linux | WAN | 192.168.158.128 |
| FortiGate | port1 - WAN | 192.168.158.130 |
| FortiGate | port2 - LAN | 10.10.0.1 |
| FortiGate | port3 - DMZ | 172.16.10.1 |
| Ubuntu SOC | ens33 | 10.10.0.20 |
| Windows Server | DMZ | 172.16.10.10 |

### Segmentación y control de acceso

| Política | Flujo | Servicios | Acción | NAT |
|---|---|---|---|---|
| 1 — WAN-TO-DMZ-HTTP | Kali → IIS | HTTP | ACCEPT | No |
| 2 — LAN-TO-WAN- | LAN → WAN | ALL | ACCEPT | Sí |
| 3 — WAN-TO-LAN-LAB | Kali → Ubuntu SOC | PING, SSH | ACCEPT | No |
| 0 — Implicit Deny | Flujos restantes | — | DENY | — |

La política WAN → LAN proporciona una excepción controlada para evaluar las capas de detección y respuesta del SOC. La DMZ admite HTTP desde Kali y restringe las conexiones nuevas hacia la LAN y la WAN. FortiGate registra el tráfico y remite eventos a Wazuh mediante Syslog UDP/514.

[Configuración del firewall](./02-FortiGate/README.md) · [Infraestructura y direccionamiento](./01-Infraestructura/README.md)

---

## 📊 Resultados obtenidos

| Indicador | Resultado |
|---|---:|
| Firmas personalizadas IDS | 6 |
| Firma personalizada IPS | 1 |
| Paquetes analizados mediante PCAP | 4,724 |
| Alertas de firmas propias en comparación PCAP | 17 |
| Alertas de denegación FortiGate en la prueba WAN | 40 |
| Sesiones FortiGate y Suricata correlacionadas | 2 |
| Detección a bloqueo en una prueba WAN | 0.577 segundos |
| Paquetes bloqueados registrados por IPS | 15 |
| Denegaciones DMZ hacia LAN en la prueba final | 10 |
| Sesiones salientes DMZ bloqueadas en FortiView (6 de diciembre) | 276 |
| Scripts de Ubuntu preparados para el repositorio | 8 |

Los indicadores corresponden a pruebas específicas del laboratorio. El intervalo de 0.577 segundos mide la transición de detección a bloqueo en una prueba WAN. Las 276 sesiones de FortiView corresponden a conexiones bloqueadas, no a ataques confirmados.

### Validación de seguridad

| Prueba | Resultado | Evidencia |
|---|---|---|
| Kali → IIS (TCP/80) | HTTP 200 OK | [Acceso web](./07-Evidencias/10-DMZ-Web-Desde-Kali.png) |
| Kali → DMZ (SMB/RDP) | Denegado | [Forward Traffic](./07-Evidencias/12-FortiGate-Forward-Traffic.png) |
| DMZ → LAN (ICMP/SSH) | Denegado; 10 registros en la prueba final | [Registros del firewall](./07-Evidencias/DMZ-a-LAN-denegaciones-FortiGate.webp) |
| DMZ → WAN | Conexiones de prueba denegadas | [FortiView](./07-Evidencias/17-FortiView-DMZ-Policies.png) |
| Reconocimiento WAN | Detección y respuesta activa | [Bloqueo automático](./07-Evidencias/Bloqueo-automatico-WAN.webp) |
| Prevención ICMP | Bloqueo selectivo mediante NFQUEUE | [Prueba IPS](./07-Evidencias/15-bloqueos-NFQUEUE.webp) |

![Políticas de seguridad de FortiGate](./07-Evidencias/05-FortiGate-Politicas.png)

**Análisis de tráfico:** la comparación sobre un mismo PCAP de 4,724 paquetes produjo 17 alertas de firmas propias frente a 0 sin esas firmas. La firma HTTP Beacon no registró coincidencias en esa captura. [Comparación de reglas](./07-Evidencias/comparacion-final.txt) · [Índice de evidencias](./07-Evidencias/INDICE-CAPTURAS.md).

## 🛡️ Capas de defensa

| Componente | Función |
|---|---|
| FortiGate | Firewall perimetral y segmentación |
| Suricata IDS | Detección de tráfico sospechoso |
| Wazuh | Centralización y análisis de eventos |
| Active Response | Bloqueo automático temporal |
| Suricata IPS | Prevención inline de tráfico seleccionado |
| FortiView | Visualización del tráfico |
| Wireshark | Análisis de paquetes y evidencias |

## 🔍 Firmas personalizadas

| SID | Detección | MITRE ATT&CK |
|---|---|---|
| 1000101 | Nmap Scan | T1046 |
| 1000102 | SMB Attempt | T1021.002 |
| 1000103 | DNS C2 | T1071.004 |
| 1000104 | User Agent | T1071.001 |
| 1000105 | HTTP Beacon | T1071.001 |
| 1000106 | WAN SSH Recon | T1046 |
| 1000190 | IPS ICMP Blocked | Prueba de prevención |

Las firmas de reconocimiento y SMB iniciales corresponden al escenario LAN histórico. La prueba WAN utiliza el direccionamiento de la arquitectura final.

---

## 📁 Estructura del repositorio

| Directorio | Contenido |
|---|---|
| [01-Infraestructura](./01-Infraestructura/) | Topología, redes y direccionamiento |
| [02-FortiGate](./02-FortiGate/) | Firewall, políticas, DMZ y Syslog |
| [03-Ubuntu-SOC](./03-Ubuntu-SOC/) | Wazuh, Suricata, Docker e instaladores |
| [04-Windows-Server](./04-Windows-Server/) | Windows Server y servicios |
| [05-Kali-Linux](./05-Kali-Linux/) | Configuración y pruebas autorizadas |
| [06-Pruebas-y-Validacion](./06-Pruebas-y-Validacion/) | Menú de sustentación |
| [07-Evidencias](./07-Evidencias/) | Resultados y evidencias |
| [08-Documentacion](./08-Documentacion/) | Manuales de implementación |

---

## ⚙️ Reproducir el laboratorio

### Requisitos

- VMware Workstation o entorno equivalente.
- Ubuntu 24.04 LTS.
- 4 núcleos de CPU como mínimo para el SOC.
- 8 GB de RAM como referencia mínima para Wazuh.
- 50 GB de almacenamiento como mínimo.
- Docker y Docker Compose.
- Python 3.
- Acceso a Internet para descargar dependencias.
- Imágenes y licencias obtenidas de fuentes oficiales.

### Descargar el repositorio

```bash
git clone https://github.com/paulem1606-commits/Silver-Comets-Trafico-Fantasma.git

cd Silver-Comets-Trafico-Fantasma
```

Si el repositorio permanece privado, se necesita autorización de acceso.

### Comprobar requisitos

```bash
bash 03-Ubuntu-SOC/scripts/01-requisitos.sh
```

### Consultar el menú de demostración

```bash
bash 03-Ubuntu-SOC/scripts/07-demo.sh
```

### Instaladores disponibles

| Script | Función |
|---|---|
| 01-requisitos.sh | Verificación de requisitos |
| 02-instalar-wazuh.sh | Preparación del despliegue Wazuh |
| 03-instalar-suricata.sh | Instalación de Suricata IDS |
| 04-integraciones.sh | Preparación de integraciones |
| 05-configurar-ips.sh | Preparación del IPS |
| 06-validar.sh | Consulta del estado del SOC |
| 07-demo.sh | Menú de demostración |
| 08-control-ips.sh | Activación y restauración de la prueba IPS |

> [!IMPORTANT]
> Consultar el manual de instalación antes de ejecutar los instaladores. Utilizar exclusivamente una máquina virtual nueva y un laboratorio autorizado.

---

## 📖 Documentación

### Componentes

- [Infraestructura de red y virtualización](./01-Infraestructura/README.md)
- [FortiGate — firewall perimetral y segmentación](./02-FortiGate/README.md)
- [Ubuntu SOC — Wazuh y Suricata](./03-Ubuntu-SOC/README.md)
- [Windows Server — DMZ e IIS](./04-Windows-Server/README.md)
- [Kali Linux — configuración y pruebas](./05-Kali-Linux/README.md)

### Manuales de implementación

| Orden | Manual |
|---:|---|
| 1 | [Configuración de VMware](./08-Documentacion/manuales/Configuracion-VMware.md) |
| 2 | [Instalación de FortiGate](./08-Documentacion/manuales/Instalacion-FortiGate.md) |
| 3 | [Instalación de Ubuntu SOC](./08-Documentacion/manuales/Instalacion-Ubuntu.md) |
| 4 | [Instalación de Windows Server](./08-Documentacion/manuales/Instalacion-Windows-Server.md) |
| 5 | [Configuración de Kali Linux](./08-Documentacion/manuales/Configuracion-Kali.md) |

### Validación y resolución de incidencias

- [Evidencias y resultados](./07-Evidencias/README.md)
- [Índice de capturas](./07-Evidencias/INDICE-CAPTURAS.md)
- [Menú de demostración](./06-Pruebas-y-Validacion/demo-final.sh)
- [Caso técnico: reasignación de interfaces VMware](./02-FortiGate/Troubleshooting.md)

El caso técnico documenta la pérdida de DHCP en WAN tras añadir la tercera NIC, el diagnóstico mediante direcciones MAC y slots PCI, y la recuperación mediante la normalización de los adaptadores VMXNET3. La corrección se validó sin reinstalar el firewall.

---

## 🏆 Alcance de excelencia

- Suricata IPS mediante NFQUEUE.
- Segmentación de red mediante DMZ.
- Dashboard de tráfico mediante FortiView.

La prueba IPS se limita al tráfico ICMP seleccionado hacia Ubuntu SOC. No representa una implementación inline de toda la red.

## Alcance operativo

La WAN utiliza una red NAT de VMware y representa un perímetro externo simulado. La excepción WAN → LAN se limita a los servicios de prueba y no representa un acceso administrativo recomendado para producción. La detección y prevención se realizan sobre el tráfico visible y seleccionado en Ubuntu SOC. La segmentación de FortiGate, la respuesta activa y el IPS constituyen controles complementarios de defensa en profundidad.

## 📋 Estado del proyecto

- [x] Implementación del laboratorio original.
- [x] Integración FortiGate, Wazuh y Suricata.
- [x] Reglas personalizadas.
- [x] Respuesta automática.
- [x] Pruebas IPS.
- [x] Segmentación DMZ.
- [x] Scripts de Ubuntu preparados.
- [x] Validación sintáctica de los scripts.
- [x] Repositorio inicial.
- [x] Documentación técnica de infraestructura, firewall, SOC, Windows Server y Kali.
- [x] Manuales de implementación de los cinco componentes.
- [x] Evidencias de segmentación, detección, respuesta y prevención.
- [x] Caso técnico de resolución de incidencias VMware.
- [ ] Validación integral del despliegue en una VM nueva.

## 🔐 Uso responsable

Este proyecto fue desarrollado exclusivamente con fines educativos y dentro de un entorno controlado.

No se distribuyen contraseñas, claves privadas, licencias ni certificados originales.

Cada usuario debe generar sus propias credenciales y adaptar las configuraciones a su entorno.

## 📚 Referencias oficiales

- [Wazuh](https://documentation.wazuh.com/)
- [Suricata](https://docs.suricata.io/)
- [Fortinet](https://docs.fortinet.com/)
- [Docker](https://docs.docker.com/)
- [MITRE ATT&CK](https://attack.mitre.org/)
- [Wireshark](https://www.wireshark.org/)

---

<div align="center">

### ☄️ SILVER COMETS

**Detectar · Analizar · Proteger · Responder**

Proyecto Final de Ciberseguridad  
ITSE — Panamá, 2026

</div>
