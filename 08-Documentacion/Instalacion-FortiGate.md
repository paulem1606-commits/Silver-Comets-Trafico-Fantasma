# Manual de instalación y configuración — FortiGate-VM64

**Silver Comets · Tráfico Fantasma**  
**Responsable:** Luis Menacho  
**Versión de referencia:** FortiOS 7.4.12 build 2902

## 1. Preparación

Utilizar una VM nueva y aislada, con la imagen FortiGate-VM64 para VMware obtenida del [portal oficial de Fortinet](https://support.fortinet.com/) y una licencia válida. La implementación original utilizó una licencia de evaluación, 1 vCPU, 2 GB de RAM y discos de 2 y 30 GB. Consultar las condiciones de licencia aplicables a la versión desplegada.

Preparar VMnet8, VMnet2 y VMnet3 según el [manual VMware](Configuracion-VMware.md). Abrir el archivo OVF compatible mediante **File → Open** en VMware Workstation, completar la importación y revisar los recursos y las tres NIC antes del primer arranque. El paquete utilizado debe incluir los discos requeridos por su plantilla. No reutilizar licencias, credenciales ni certificados del entorno original.

## 2. Primer arranque y administración

Encender la VM y entrar a la consola local. Completar la autenticación inicial y establecer una contraseña administrativa propia según la imagen y licencia utilizadas. Realizar la activación correspondiente de FortiGate-VM. Mantener la consola disponible durante la configuración de red.

```text
get system status
get system interface physical
show system interface
```

Comprobar que las tres NIC están presentes y correctamente asociadas. En instalaciones existentes, revisar las políticas y objetos antes de aplicar los bloques siguientes: los identificadores numéricos utilizados corresponden a una configuración de laboratorio, no a una restauración integral.

## 3. Configurar las interfaces

Desde la CLI local:

```text
config system global
    set hostname "FGT-LUIS"
    set timezone "America/Panama"
end
config system interface
    edit "port1"
        set mode dhcp
        set defaultgw enable
        set alias "WAN"
        set role wan
        set allowaccess ping https ssh
    next
    edit "port2"
        set mode static
        set ip 10.10.0.1 255.255.255.0
        set alias "LAN-INTERNA"
        set role lan
        set allowaccess ping https ssh
    next
    edit "port3"
        set mode static
        set ip 172.16.10.1 255.255.255.0
        set alias "DMZ-ATLANTICO"
        set role dmz
        set allowaccess ping
    next
end
```

Verificar el estado y la ruta predeterminada obtenida por DHCP:

```text
get system interface physical
get router info routing-table all
```

| Puerto | Dirección de referencia | Red |
|---|---|---|
| port1 | 192.168.158.130/24 (DHCP) | VMnet8 |
| port2 | 10.10.0.1/24 | VMnet2 |
| port3 | 172.16.10.1/24 | VMnet3 |

La ruta predeterminada debe utilizar el gateway NAT de VMware, `192.168.158.2` en la topología de referencia. No agregar una ruta duplicada si DHCP ya la instaló.

Desde el anfitrión, abrir `https://192.168.158.130` utilizando la dirección WAN asignada. Verificar la identidad del certificado del laboratorio antes de confiar en él. El acceso HTTPS/SSH por WAN se limita al entorno NAT de pruebas; en producción debe utilizarse una red de gestión restringida.

![Interfaces FortiGate](../../07-Evidencias/04-FortiGate-Interfaces.png)

## 4. DHCP de LAN

En **Network → Interfaces → port2**, comprobar si existe un servidor DHCP. Si existe, editarlo en lugar de crear otro. En CLI, consultar `show system dhcp server`. El bloque siguiente utiliza el ID 2 del laboratorio; en una VM nueva verificar que esté libre o corresponda a port2.

```text
config system dhcp server
    edit 2
        set interface "port2"
        set default-gateway 10.10.0.1
        set netmask 255.255.255.0
        set lease-time 604800
        set dns-service specify
        set dns-server1 1.1.1.1
        set dns-server2 8.8.8.8
        config ip-range
            edit 1
                set start-ip 10.10.0.100
                set end-ip 10.10.0.200
            next
        end
    next
end
```

Ubuntu SOC y Windows Server utilizan direcciones estáticas. Mantener deshabilitado el DHCP en port3.

## 5. Objetos de red

Confirmar primero la IP de Kali con `ip -4 -br addr`. Si difiere de `192.168.158.128`, sustituirla en el objeto KALI-WAN y en las configuraciones del SOC que dependan de ella.

```text
config firewall address
    edit "KALI-WAN"
        set subnet 192.168.158.128 255.255.255.255
        set associated-interface "port1"
    next
    edit "UBUNTU-SOC"
        set subnet 10.10.0.20 255.255.255.255
        set associated-interface "port2"
    next
    edit "DMZ-WEB-SERVER"
        set subnet 172.16.10.10 255.255.255.255
        set associated-interface "port3"
    next
end
```

## 6. Políticas de seguridad

Consultar `show firewall policy` y revisar **Policy & Objects → Firewall Policy**. Los tres bloques reproducen las políticas de referencia en una VM dedicada al laboratorio. Si existen políticas de fábrica o de otra configuración, resolver conflictos antes de aplicar; no añadir una cuarta política innecesaria. Los servicios HTTP, PING y SSH son objetos predefinidos de FortiOS.

```text
config firewall policy
    edit 1
        set name "WAN-TO-DMZ-HTTP"
        set srcintf "port1"
        set dstintf "port3"
        set srcaddr "KALI-WAN"
        set dstaddr "DMZ-WEB-SERVER"
        set action accept
        set schedule "always"
        set service "HTTP"
        set nat disable
        set logtraffic all
    next
    edit 2
        set name "LAN-TO-WAN-"
        set srcintf "port2"
        set dstintf "port1"
        set srcaddr "all"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "ALL"
        set nat enable
        set logtraffic all
    next
    edit 3
        set name "WAN-TO-LAN-LAB"
        set srcintf "port1"
        set dstintf "port2"
        set srcaddr "KALI-WAN"
        set dstaddr "UBUNTU-SOC"
        set action accept
        set schedule "always"
        set service "PING" "SSH"
        set nat disable
        set logtraffic all
        set logtraffic-start enable
    next
end
```

| ID | Función | NAT |
|---|---|---|
| 1 | HTTP desde Kali hacia IIS | No |
| 2 | Salida de LAN hacia WAN | Sí |
| 3 | PING y SSH desde Kali hacia SOC para validación defensiva | No |
| 0 | Denegación implícita de flujos no autorizados | — |

El firewall mantiene el estado de las sesiones autorizadas, por lo que las respuestas HTTP no requieren una política inversa. No se configura una política DMZ → LAN ni DMZ → WAN. La política 3 es una excepción de laboratorio y debe retirarse al finalizar las pruebas. La política 2 utiliza egreso amplio; para producción se recomienda mínimo privilegio por servicio y destino.

![Políticas implementadas](../../07-Evidencias/05-FortiGate-Politicas.png)

## 7. Registros, Syslog y hora

Habilitar el registro de la política implícita, almacenamiento local en disco cuando esté disponible y envío al SOC. El receptor Syslog se configura mediante el [manual Ubuntu](Instalacion-Ubuntu.md).

```text
config log setting
    set fwpolicy-implicit-log enable
end
config log disk setting
    set status enable
end
config log syslogd setting
    set status enable
    set server "10.10.0.20"
    set mode udp
    set port 514
    set source-ip "10.10.0.1"
    set facility local7
    set format default
end
config system ntp
    set ntpsync enable
end
```

Si el dispositivo no dispone de almacenamiento local compatible, revisar los destinos de registro disponibles. Confirmar que se incluyen eventos de tráfico reenviado y que el SOC recibe los registros. Syslog UDP no cifra ni garantiza entrega; se utiliza exclusivamente en la LAN de laboratorio.

```text
show full-configuration log syslogd setting
show full-configuration log syslogd filter
diagnose sys ntp status
execute time
execute ping-options source 10.10.0.1
execute ping 10.10.0.20
execute ping-options reset
```

![Configuración Syslog](../../07-Evidencias/06-FortiGate-Syslog.png)

## 8. Validación funcional

Completar la configuración de [Kali](Configuracion-Kali.md), [Windows Server](Instalacion-Windows-Server.md) y Ubuntu antes de probar. Realizar las comprobaciones solamente dentro de las redes autorizadas.

| Origen | Destino | Prueba | Resultado esperado |
|---|---|---|---|
| Kali | IIS | HTTP TCP/80 | 200 OK, política 1 |
| Kali | IIS | TCP/445 y TCP/3389 | Denegado |
| Kali | Ubuntu | ICMP y TCP/22 | Permitido por política 3 antes de una respuesta defensiva |
| Windows DMZ | Ubuntu | ICMP y TCP/22 | Denegado |
| Windows DMZ | WAN | Conexión nueva de prueba | Denegado |

En **Log & Report → Forward Traffic**, filtrar por origen, destino y hora; verificar Action y Policy ID. Un timeout de cliente se atribuye al firewall solo cuando existe un registro de denegación correspondiente.

![Validación de tráfico permitido y denegado](../../07-Evidencias/12-FortiGate-Forward-Traffic.png)

En **Dashboard → FortiView Sources**, seleccionar el intervalo de prueba y examinar sesiones, destinos y políticas. Los contadores representan sesiones registradas, no un recuento de intrusiones confirmadas.

[FortiView: orígenes](../../07-Evidencias/14-FortiView-Sources.png) · [Políticas aplicadas a DMZ](../../07-Evidencias/17-FortiView-DMZ-Policies.png)

## 9. Respaldo y operación

Guardar una copia privada de la configuración mediante la opción **Configuration → Backup** del menú administrativo de FortiGate. Proteger el archivo y conservarlo fuera del repositorio. Comprobar las interfaces, concesiones DHCP, rutas y políticas después de reiniciar. Si cambian las IP de WAN, actualizar los objetos, rutas de Kali y parámetros del SOC que dependan de ellas antes de repetir la validación.

[Documentación técnica](../../02-FortiGate/README.md) · [Diagnóstico de NIC virtuales](../../02-FortiGate/Troubleshooting.md) · [Índice de evidencias](../../07-Evidencias/INDICE-CAPTURAS.md)

## Referencias

- [FortiOS — documentación oficial](https://docs.fortinet.com/product/fortigate/7.4)
- [Licencia de evaluación FortiGate-VM](https://docs.fortinet.com/document/fortigate/7.4.11/administration-guide/441460)
- [CLI DHCP](https://docs.fortinet.com/document/fortigate/7.4.9/cli-reference/121865377/config-system-dhcp-server)
- [CLI Syslog](https://docs.fortinet.com/document/fortigate/7.4.10/cli-reference/141516630/config-log-syslogd-setting)

**Validación:** configuración y pruebas realizadas en el entorno original. Los bloques de reconstrucción condensan la configuración relevante y requieren una prueba integral en una VM nueva; no constituyen un respaldo de restauración.
