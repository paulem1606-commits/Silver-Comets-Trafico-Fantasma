# Windows Server 2022 — servicio web en DMZ

**Responsable de DMZ e IIS:** Luis Menacho

## Implementación

El servidor IIS actúa como servicio web de la zona desmilitarizada. Su publicación permite validar el acceso selectivo desde la WAN, mientras FortiGate restringe las conexiones entre la DMZ y las demás redes.

| Parámetro | Valor |
|---|---|
| Sistema | Windows Server 2022 |
| Recursos | 2 vCPU, 4 GB RAM, disco de 45 GB |
| Red virtual | VMnet3 Host-only |
| Interfaz | Ethernet0 |
| IPv4 | `172.16.10.10/24` |
| Gateway | `172.16.10.1` |
| Servicio | IIS, TCP/80 |

Se reutilizó una máquina virtual existente y se configuraron su red e IIS. Para un despliegue independiente se recomienda una instalación nueva de Windows Server 2022 dedicada al servicio web, sin roles de controlador de dominio heredados.

## Configuración

En VMware Workstation, conectar el adaptador mediante **VM → Settings → Network Adapter → Custom: VMnet3**. En PowerShell elevado, identificar el índice de la interfaz con `Get-NetAdapter`. En el laboratorio, Ethernet0 utilizó el índice 12.

```powershell
Get-NetAdapter
Get-NetIPConfiguration
Set-NetIPInterface -InterfaceIndex 12 -AddressFamily IPv4 -Dhcp Disabled
New-NetIPAddress -InterfaceIndex 12 -IPAddress 172.16.10.10 -PrefixLength 24 -DefaultGateway 172.16.10.1
```

El bloque de asignación corresponde a una interfaz sin configuración estática previa; adaptar el índice a la VM utilizada.

### IIS

```powershell
Install-WindowsFeature -Name Web-Server -IncludeManagementTools
Get-Service W3SVC
Invoke-WebRequest -Uri http://172.16.10.10 -UseBasicParsing | Select-Object StatusCode, StatusDescription
```

El servicio W3SVC quedó en estado `Running` y la consulta local devolvió `200 OK`.

![Configuración IPv4 y comprobación local del servicio IIS](../07-Evidencias/09-DMZ-Configuracion-IIS.png)

## Validación de acceso y aislamiento

Desde Kali, la solicitud HTTP a `172.16.10.10` obtuvo respuesta del servidor. Las conexiones a SMB (TCP/445) y RDP (TCP/3389) fueron denegadas por FortiGate.

![Servicio IIS accesible desde Kali WAN](../07-Evidencias/10-DMZ-Web-Desde-Kali.png)

El 7 de diciembre se verificó el aislamiento de la DMZ frente a Ubuntu SOC activo:

```powershell
ping 10.10.0.20
Test-NetConnection 10.10.0.20 -Port 22
```

| Prueba | Resultado |
|---|---|
| ICMP hacia Ubuntu | 100 % de pérdida |
| TCP/22 hacia Ubuntu | `TcpTestSucceeded: False` |
| Registro de FortiGate | 10 denegaciones visibles por Implicit Deny |

![Prueba de aislamiento desde Windows Server](../07-Evidencias/DMZ-a-LAN-prueba-Windows.webp)

[Registros de denegación DMZ → LAN](../07-Evidencias/DMZ-a-LAN-denegaciones-FortiGate.webp) · [Salida DMZ → WAN denegada](../07-Evidencias/20-DMZ-Egreso-Implicit-Deny.png)

## Consideraciones de operación

El monitoreo de esta implementación se realiza mediante FortiGate y el SOC Ubuntu. Se mantuvo el firewall local de Windows habilitado. La máquina reutilizada conservaba roles y componentes de un entorno anterior; la integración de un agente de endpoint y el hardening integral del servidor quedan fuera de las validaciones documentadas. Para producción se recomienda un servidor dedicado, HTTPS, actualizaciones y gestión de endpoints.

[FortiGate](../02-FortiGate/README.md) · [Pruebas desde Kali](../05-Kali-Linux/README.md)
