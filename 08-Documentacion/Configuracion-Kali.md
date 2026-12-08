# Manual de configuración — Kali Linux

**Silver Comets · Tráfico Fantasma**  
**Responsable:** Luis Menacho

## 1. Preparación de la estación

Kali representa el origen externo simulado del laboratorio. Obtener la imagen VMware oficial desde [Kali Linux](https://www.kali.org/get-kali/), extraerla y abrir el archivo `.vmx` con **File → Open** en VMware Workstation. Establecer credenciales propias y verificar los recursos asignados según la capacidad del anfitrión.

Con la VM apagada, abrir **VM → Settings → Network Adapter → Custom: VMnet8**. Mantener una única NIC activa, conectada a la WAN NAT. Desconectar cualquier adaptador adicional hacia LAN o DMZ. Así las pruebas hacia ambas zonas atraviesan FortiGate.

## 2. Direccionamiento WAN

Encender Kali, abrir la terminal y consultar:

```bash
ip -4 -br addr
ip route
nmcli connection show --active
```

| Parámetro | Valor de referencia |
|---|---|
| Red | VMnet8 NAT |
| Interfaz | eth0 |
| Perfil | Wired connection 1 |
| Dirección DHCP | 192.168.158.128/24 |
| Gateway predeterminado | 192.168.158.2 |
| Siguiente salto a LAN y DMZ | 192.168.158.130 (FortiGate) |

Si el perfil no utiliza DHCP, revisar su configuración desde NetworkManager y establecer IPv4 automática en la NIC dedicada a WAN. Verificar las IP asignadas a Kali y FortiGate antes de crear las rutas.

## 3. Configurar rutas persistentes

La ruta predeterminada se conserva a través del NAT de VMware. Se agregan rutas específicas para las dos redes protegidas. Comprobar primero las rutas almacenadas:

```bash
nmcli -f ipv4.method,ipv4.routes connection show "Wired connection 1"
```

En un perfil nuevo que aún no tiene estas rutas, ejecutar:

```bash
sudo nmcli connection modify "Wired connection 1" +ipv4.routes "10.10.0.0/24 192.168.158.130"
sudo nmcli connection modify "Wired connection 1" +ipv4.routes "172.16.10.0/24 192.168.158.130"
sudo nmcli device reapply eth0
```

Adaptar el nombre del perfil, la interfaz y el siguiente salto si difieren de los valores de referencia. Si las rutas ya existen, conservarlas o corregir las entradas específicas en lugar de agregarlas nuevamente. Si `device reapply` no aplica el cambio, reactivar el perfil desde la consola local; la conexión se interrumpirá temporalmente.

## 4. Verificar el enrutamiento

```bash
ip route
nmcli -g ipv4.routes connection show "Wired connection 1" | fold -s -w 80
ip route get 10.10.0.20
ip route get 172.16.10.10
ip route get 8.8.8.8
```

Las consultas hacia LAN y DMZ deben indicar `via 192.168.158.130 dev eth0`; la consulta hacia Internet debe conservar el gateway NAT `192.168.158.2`. Comprobar nuevamente tras reiniciar Kali. La persistencia de las rutas no garantiza que el siguiente salto siga siendo válido si cambia la concesión DHCP del firewall.

![Direccionamiento y rutas de Kali](../../07-Evidencias/08-Kali-Rutas-Permanentes.png)

## 5. Herramientas de validación

Comprobar las herramientas disponibles:

```bash
command -v curl nc ping nmap wireshark
```

Si alguna falta, instalar únicamente los paquetes necesarios desde los repositorios oficiales de Kali mediante APT, durante la preparación de la estación. Las comprobaciones siguientes utilizan `curl`, `nc` y `ping`. Nmap se utiliza para reconocimiento autorizado; el SOC registra y analiza los resultados de las pruebas. Wireshark permite inspeccionar capturas PCAP.

## 6. Validar el acceso selectivo hacia DMZ

Con FortiGate e IIS activos:

```bash
curl -I --connect-timeout 5 http://172.16.10.10
nc -nvz -w 3 172.16.10.10 445
nc -nvz -w 3 172.16.10.10 3389
```

| Servicio | Resultado de referencia |
|---|---|
| HTTP TCP/80 | 200 OK, política 1 |
| SMB TCP/445 | Timeout, Implicit Deny |
| RDP TCP/3389 | Timeout, Implicit Deny |

Abrir `http://172.16.10.10` en Firefox dentro de Kali para verificar el sitio IIS. Correlacionar las pruebas de conectividad con las decisiones registradas en FortiGate.

![Validación de servicios](../../07-Evidencias/11-DMZ-Pruebas-Seguridad.png)

## 7. Validar el acceso controlado hacia SOC

Con Ubuntu SOC activo, coordinar la prueba con el responsable del IDS/IPS y comprobar que no exista un bloqueo temporal previo. La política WAN-TO-LAN-LAB permite ICMP y SSH exclusivamente desde el objeto KALI-WAN hacia UBUNTU-SOC.

```bash
ping -c 4 10.10.0.20
nc -nvz -w 3 10.10.0.20 22
```

Estas comprobaciones verifican conectividad, no autenticación ni acceso administrativo. Una respuesta activa o una prueba IPS en curso puede modificar el resultado. Consultar el [manual Ubuntu SOC](Instalacion-Ubuntu.md) para coordinar las pruebas de detección, prevención y recuperación y el [índice de evidencias](../../07-Evidencias/INDICE-CAPTURAS.md) para revisar los resultados históricos. Las pruebas LAN iniciales utilizaron una topología distinta de la WAN final.

[Detección WAN SSH](../../07-Evidencias/Deteccion-WAN-SSH.webp) · [Registros de tráfico](../../07-Evidencias/12-FortiGate-Forward-Traffic.png)

## 8. Mantenimiento y alcance

Revisar las concesiones DHCP, los objetos de dirección de FortiGate y las reglas del SOC cuando cambie el direccionamiento. Mantener Kali aislada de redes ajenas a la práctica. Todas las pruebas se limitan a los equipos y servicios autorizados de Silver Comets.

[Documentación técnica Kali](../../05-Kali-Linux/README.md) · [Arquitectura](../../01-Infraestructura/README.md) · [Manual FortiGate](Instalacion-FortiGate.md)

**Validación:** rutas persistentes, acceso HTTP y restricciones de servicios comprobados en el laboratorio original. El despliegue de una nueva estación requiere verificar sus interfaces, concesiones DHCP y perfil NetworkManager.
