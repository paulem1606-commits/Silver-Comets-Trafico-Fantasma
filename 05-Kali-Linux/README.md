# Kali Linux — estación de pruebas autorizadas

**Responsable:** Luis Menacho.  
**Silver Comets | Reto 3 — Tráfico fantasma**

## 1. Configuración de red

Kali representa el origen externo controlado. En la topología final solo tiene `eth0` conectado a VMnet8 NAT; se desconectó el adaptador LAN utilizado en ensayos históricos. No se utiliza una conexión directa a la LAN para las pruebas finales.

| Parámetro | Valor observado |
|---|---|
| Interfaz | eth0 |
| IPv4 por DHCP | 192.168.158.128/24 |
| Gateway NAT VMware | 192.168.158.2 |
| Próximo salto hacia LAN y DMZ | 192.168.158.130 (FortiGate WAN) |
| Perfil NetworkManager | Wired connection 1 |

En VMware, **VM → Settings → Network Adapter**, conectar únicamente VMnet8. Comprobar en Kali:

```bash
ip -4 -br addr
ip route
nmcli connection show --active
```

## 2. Rutas persistentes

El gateway predeterminado de Kali continúa siendo VMware NAT. Las redes protegidas tienen rutas específicas vía FortiGate. Verificar antes la IP WAN del firewall y el nombre real del perfil de NetworkManager. En una configuración nueva, agregar las rutas únicamente si aún no existen:

```bash
sudo nmcli connection modify "Wired connection 1" +ipv4.routes "10.10.0.0/24 192.168.158.130"
sudo nmcli connection modify "Wired connection 1" +ipv4.routes "172.16.10.0/24 192.168.158.130"
sudo nmcli device reapply eth0
```

Comprobar configuración y decisión de enrutamiento:

```bash
nmcli -f ipv4.method,ipv4.routes connection show "Wired connection 1"
ip route
ip route get 10.10.0.20
ip route get 172.16.10.10
```

Las dos rutas deben utilizar el FortiGate como siguiente salto. Si cambian las concesiones DHCP, revisar los objetos del firewall y estas rutas. No modificar innecesariamente una configuración ya funcional.

![Direccionamiento y rutas de Kali](../07-Evidencias/08-Kali-Rutas-Permanentes.png)

## 3. Herramientas y pruebas

| Herramienta | Uso en el laboratorio |
|---|---|
| ip / nmcli | Direccionamiento y rutas persistentes |
| Firefox / curl | Validación HTTP de IIS |
| netcat (nc) | Comprobación de conectividad TCP a servicios de la DMZ |
| Nmap | Reconocimiento controlado en ensayos IDS |
| Wireshark / PCAP | Análisis posterior del tráfico, documentado junto al SOC |

Ejecutar únicamente contra las IP propias del laboratorio:

```bash
curl -I --connect-timeout 5 http://172.16.10.10
nc -nvz -w 3 172.16.10.10 445
nc -nvz -w 3 172.16.10.10 3389
```

HTTP devolvió `200 OK`; SMB y RDP no completaron conexión. El firewall registró los correspondientes flujos permitidos y denegados. Los timeouts por sí solos no identifican la causa del bloqueo.

![Pruebas HTTP, SMB y RDP](../07-Evidencias/11-DMZ-Pruebas-Seguridad.png)

![Registros del firewall](../07-Evidencias/12-FortiGate-Forward-Traffic.png)

## 4. Integración con el SOC

La política ID 3 autoriza únicamente PING y SSH desde Kali WAN hacia Ubuntu SOC. Su finalidad es reproducir tráfico que el perímetro ha permitido, para observar detección y respuesta en capas posteriores. La prueba de reconocimiento WAN se distingue del reconocimiento LAN histórico; no se supone que los paquetes SMB, DNS o HTTP de los ensayos históricos atraviesen la política ID 3 actual.

No se afirma que se haya vulnerado FortiGate, obtenido acceso administrativo a Ubuntu ni completado una intrusión real. Los resultados IDS/IPS y respuesta activa se documentan en [Ubuntu SOC](../03-Ubuntu-SOC/README.md).

## 5. Uso responsable

Encender Kali durante pruebas autorizadas. Mantener el entorno aislado, sin ejecutar pruebas contra redes o equipos ajenos. No publicar credenciales ni respaldos sensibles. La política de salida NAT de FortiGate no controla el tráfico de Kali que sale directamente por el gateway VMware NAT.

[Infraestructura](../01-Infraestructura/README.md) · [FortiGate](../02-FortiGate/README.md) · [Evidencias](../07-Evidencias/)
