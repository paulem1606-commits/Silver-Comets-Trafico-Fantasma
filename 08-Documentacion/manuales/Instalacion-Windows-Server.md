# Manual de instalación — Windows Server 2022 e IIS

**Silver Comets · Tráfico Fantasma**  
**Responsable de DMZ e IIS:** Luis Menacho

## 1. Preparación de la máquina virtual

El servidor web de la DMZ utiliza IIS sobre Windows Server 2022. Para reconstruir el entorno, se recomienda una VM dedicada al servicio web, sin roles de dominio innecesarios. Obtener la imagen de instalación desde el [Centro de evaluación de Microsoft](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2022) o mediante una licencia válida.

En VMware Workstation:

1. Seleccionar **File → New Virtual Machine → Typical**.
2. Seleccionar la ISO de Windows Server 2022 y completar el asistente. Asignar como referencia 2 vCPU, 4 GB de RAM y 45 GB de disco.
3. En **VM → Settings → Network Adapter**, elegir **Custom → VMnet3** y activar **Connect at power on**.
4. Encender la VM, instalar Windows Server 2022 con Desktop Experience si se requiere administración gráfica y establecer una contraseña administrativa propia.
5. Instalar las actualizaciones necesarias antes de aislar la VM definitivamente, mediante un procedimiento de aprovisionamiento autorizado. No habilitar salida permanente de la DMZ para instalar dependencias.

El entorno original reutilizó una VM existente; el procedimiento de instalación limpia es una propuesta de reconstrucción. La configuración de red, instalación de IIS y validación del servicio sí fueron ejecutadas en el laboratorio.

## 2. Configuración IPv4

| Parámetro | Valor |
|---|---|
| Red | VMnet3 Host-only |
| Dirección | 172.16.10.10/24 |
| Máscara | 255.255.255.0 |
| Gateway | 172.16.10.1 |
| DHCP | Deshabilitado |

Abrir PowerShell como administrador y consultar las interfaces:

```powershell
Get-NetAdapter
Get-NetIPConfiguration
Get-NetIPAddress -AddressFamily IPv4
```

Identificar la NIC conectada a VMnet3. En la máquina original fue Ethernet0, índice 12. El siguiente bloque supone una interfaz dedicada sin otra dirección IPv4 estática ni gateway previo. Si existen configuraciones anteriores, revisarlas antes de sustituirlas; no eliminar indiscriminadamente direcciones o rutas.

```powershell
$nic = 12 # Sustituir por el índice de la interfaz identificada
Set-NetIPInterface -InterfaceIndex $nic -AddressFamily IPv4 -Dhcp Disabled
New-NetIPAddress -InterfaceIndex $nic -IPAddress 172.16.10.10 -PrefixLength 24 -DefaultGateway 172.16.10.1
```

Para este servicio HTTP por IP no es necesario configurar un DNS público. Verificar la conectividad con el firewall:

```powershell
ipconfig
ping 172.16.10.1
```

El gateway debe corresponder a port3 de FortiGate.

## 3. Instalar IIS

En PowerShell elevado:

```powershell
Install-WindowsFeature -Name Web-Server -IncludeManagementTools
Get-WindowsFeature -Name Web-Server
Get-Service W3SVC
```

Si el instalador solicita reiniciar, hacerlo antes de validar. Si W3SVC está detenido, revisar los eventos del servicio y su configuración antes de iniciarlo. Desde **Server Manager → Tools → Internet Information Services (IIS) Manager**, expandir el servidor y **Sites → Default Web Site**. Verificar que el sitio esté iniciado y tenga un binding HTTP en TCP/80.

Mantener Windows Defender Firewall habilitado. Revisar en `wf.msc` las reglas de entrada para el servicio World Wide Web y permitir únicamente el tráfico necesario. Si se requiere una regla propia, limitarla al origen de Kali del laboratorio, TCP/80, y al perfil de red correspondiente. Revisar también las reglas HTTP preexistentes, ya que una regla adicional más restrictiva no anula otras reglas permisivas. No habilitar SMB, RDP ni otros servicios para la demostración.

## 4. Validar el servicio local

```powershell
Invoke-WebRequest -Uri http://172.16.10.10 -UseBasicParsing |
    Select-Object StatusCode, StatusDescription
```

Resultado de referencia: `200 OK`, con W3SVC en estado `Running`.

![Configuración IPv4 y estado de IIS](../../07-Evidencias/09-DMZ-Configuracion-IIS.png)

## 5. Validar el acceso desde WAN

Completar la política WAN-TO-DMZ-HTTP en el [manual FortiGate](Instalacion-FortiGate.md) y las rutas de [Kali](Configuracion-Kali.md). En la terminal de Kali:

```bash
curl -I --connect-timeout 5 http://172.16.10.10
nc -nvz -w 3 172.16.10.10 445
nc -nvz -w 3 172.16.10.10 3389
```

HTTP debe responder; SMB y RDP deben quedar denegados por FortiGate. Confirmar las decisiones mediante Forward Traffic y comprobar el sitio desde Firefox en Kali.

![Acceso HTTP al servicio IIS](../../07-Evidencias/10-DMZ-Web-Desde-Kali.png)

[Registros de aceptación y denegación](../../07-Evidencias/12-FortiGate-Forward-Traffic.png)

## 6. Validar el aislamiento de la DMZ

Con Ubuntu SOC activo y conectado a la LAN, ejecutar en PowerShell de Windows Server:

```powershell
ping 10.10.0.20
Test-NetConnection 10.10.0.20 -Port 22
ping 192.168.158.128
```

En FortiGate, abrir **Log & Report → Forward Traffic** y filtrar por origen `172.16.10.10`, destino y hora de la prueba. Verificar `Deny / Implicit Deny` en los flujos iniciados desde la DMZ. La prueba final del 7 de diciembre registró 100 % de pérdida ICMP, fallo de TCP/22 y diez denegaciones visibles hacia Ubuntu SOC.

![Prueba de aislamiento desde Windows](../../07-Evidencias/DMZ-a-LAN-prueba-Windows.webp)

[Denegaciones en FortiGate](../../07-Evidencias/DMZ-a-LAN-denegaciones-FortiGate.webp)

## 7. Operación y seguridad

Mantener el servidor dedicado a IIS, aplicar actualizaciones mediante un canal administrado, revisar servicios habilitados y conservar el firewall local. Para producción se recomienda HTTPS, control de administración y monitoreo de endpoints. La versión original conservaba componentes de un laboratorio anterior; el hardening integral y el despliegue de un agente de endpoint no se incluyen entre los controles validados en este escenario. El monitoreo demostrado se basa en FortiGate y el SOC.

[Documentación técnica de Windows Server](../../04-Windows-Server/README.md) · [Índice de evidencias](../../07-Evidencias/INDICE-CAPTURAS.md)

**Validación:** configuración de red, IIS y aislamiento comprobados en la VM original. La instalación limpia completa requiere una prueba adicional.
