# Windows Server 2022 — servidor web DMZ

**Responsable de la configuración DMZ e IIS:** Luis Menacho.  
**Silver Comets | Reto 3 — Tráfico fantasma**

## 1. Función y alcance

El servidor proporciona un servicio web IIS para comprobar acceso selectivo desde WAN y aislamiento de la DMZ. Se reutilizó una VM de un laboratorio anterior, `WS2022-WAZUH-OMEGA`, hostname `SRV-RADIUS`, con roles AD DS/DNS/NPAS existentes. No se instaló Windows desde cero en este proyecto. Para reproducirlo se recomienda una VM nueva y dedicada, sin controlador de dominio en DMZ.

| Parámetro | Valor |
|---|---|
| Sistema | Windows Server 2022 |
| Recursos observados | 2 vCPU, 4 GB RAM, 45 GB disco |
| VMware | VMnet3 Host-only |
| Interfaz | Ethernet0 |
| IPv4 | 172.16.10.10/24 |
| Gateway | 172.16.10.1 |
| Servicio | IIS, TCP/80 |

## 2. Configuración reproducible

En VMware, abrir **VM → Settings → Network Adapter**, seleccionar **Custom: VMnet3**, activar Connected y Connect at power on. Verificar que solo haya una interfaz de red conectada. En una VM nueva, iniciar sesión como administrador y abrir PowerShell elevado.

Primero comprobar la interfaz y su configuración:

```powershell
Get-NetAdapter
Get-NetIPConfiguration
```

En la VM utilizada, el índice de Ethernet0 era 12. En otra VM identificar el índice real antes de ejecutar los siguientes comandos. Aplicar solo sobre una interfaz nueva sin una IP estática previa; si ya está configurada, comprobar en lugar de duplicar direcciones.

```powershell
Set-NetIPInterface -InterfaceIndex 12 -AddressFamily IPv4 -Dhcp Disabled
New-NetIPAddress -InterfaceIndex 12 -IPAddress 172.16.10.10 -PrefixLength 24 -DefaultGateway 172.16.10.1
```

Instalar IIS y comprobarlo:

```powershell
Install-WindowsFeature -Name Web-Server -IncludeManagementTools
Get-Service W3SVC
ipconfig
Invoke-WebRequest -Uri http://172.16.10.10 -UseBasicParsing | Select-Object StatusCode, StatusDescription
```

Resultado comprobado: W3SVC `Running`, IP y gateway correctos, HTTP `200 OK`.

![Configuración IP y servicio IIS](../07-Evidencias/09-DMZ-Configuracion-IIS.png)

## 3. Pruebas de seguridad

Desde Kali conectado a WAN, abrir `http://172.16.10.10` en Firefox. El acceso está limitado por la política FortiGate ID 1 a la IP Kali y servicio HTTP. No se requiere VIP en esta topología enrutada.

![IIS accesible desde Kali](../07-Evidencias/10-DMZ-Web-Desde-Kali.png)

| Flujo | Resultado observado |
|---|---|
| Kali → DMZ TCP/80 | HTTP 200 OK |
| Kali → DMZ TCP/445 y TCP/3389 | Timeout y Deny de FortiGate |
| DMZ → WAN | Intentos seleccionados denegados |
| DMZ → Ubuntu SOC ICMP y TCP/22 | Denegados el 7 de diciembre, 10 registros visibles |

Desde Windows, con Ubuntu SOC encendido, se ejecutó:

```powershell
ping 10.10.0.20
Test-NetConnection 10.10.0.20 -Port 22
```

Resultado: 100 % de pérdida ICMP y `TcpTestSucceeded: False`. Los registros de FortiGate confirman `Implicit Deny`, no simplemente un timeout sin explicación. Consultar el [índice de evidencias](../07-Evidencias/) y los archivos DMZ-a-LAN.

Para la salida desde la DMZ, la evidencia `20-DMZ-Egreso-Implicit-Deny.png` muestra registros del FortiGate cuyo origen es `172.16.10.10` y cuyo resultado es `Deny / Implicit Deny` para intentos seleccionados hacia destinos externos, incluidos DNS y PING. La etiqueta `SVC-WAZUH-AGENT` aparece en algunos registros, pero la captura no permite identificar qué proceso la originó ni confirma que ese agente esté integrado con el SOC de este proyecto.

![Registros de intentos de salida DMZ denegados](../07-Evidencias/20-DMZ-Egreso-Implicit-Deny.png)


## 4. Controles y limitaciones

- Se mantuvo el firewall local de Windows habilitado; no se documenta un hardening integral ni una auditoría de cumplimiento.
- El aislamiento entre zonas lo aplica FortiGate: no hay política que permita iniciar conexiones DMZ → LAN o DMZ → WAN. Las respuestas de sesiones HTTP autorizadas sí son permitidas por el seguimiento de estado.
- El agente Wazuh del laboratorio anterior puede explicar intentos de salida hacia su antiguo destino; no se confirma su configuración ni se presenta como agente integrado al SOC actual.
- No se ha demostrado instalación de Sysmon, GLPI o un agente Windows integrado en este escenario final. El monitoreo mostrado corresponde al firewall y al SOC Ubuntu.
- IIS utiliza HTTP para la prueba académica. En producción utilizar un servidor dedicado, HTTPS, actualizaciones, acceso administrativo restringido y monitoreo de endpoint.

[Políticas FortiGate](../02-FortiGate/README.md) · [Evidencias](../07-Evidencias/)
