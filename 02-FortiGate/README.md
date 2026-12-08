# FortiGate — firewall perimetral y segmentación

**Responsable:** Luis Menacho  
**Equipo:** Silver Comets — Reto 3, «Tráfico Fantasma»  
**Plataforma documentada:** FortiGate-VM64, FortiOS 7.4.12 build 2902  
**Nombre del equipo:** `FGT-LUIS`

## 1. Alcance dentro del proyecto

FortiGate cumple tres funciones en este laboratorio:

1. Separar las redes WAN, LAN y DMZ.
2. Aplicar reglas explícitas para permitir únicamente los flujos de prueba seleccionados.
3. Registrar tráfico permitido y denegado, y enviar eventos por Syslog al SOC para su análisis en Wazuh.

La detección de red IDS/IPS corresponde a **Suricata en Ubuntu SOC**. En esta implementación no se está presentando FortiGate como un IPS con inspección profunda ni como un WAF.

**WAF/ModSecurity no forma parte del escenario final.** El servicio publicado en la DMZ es IIS en Windows Server 2022 y el control de acceso HTTP lo realiza la política del firewall. No debe afirmarse que ese HTTP está protegido por ModSecurity o por un reverse proxy WAF.

## 2. Topología y direccionamiento real

| Interfaz FortiGate | Red VMware | Dirección/interfaz | Función |
|---|---|---|---|
| `port1` — WAN | VMnet8 (NAT) | `192.168.158.130/24` observada; asignación DHCP | Red externa simulada / Kali |
| `port2` — LAN-INTERNA | VMnet2 (Bridged) | `10.10.0.1/24` | Red interna y SOC |
| `port3` — DMZ-ATLANTICO | VMnet3 (Host-only) | `172.16.10.1/24` | Segmento aislado para el servidor web |

| Equipo | Dirección observada | Ubicación |
|---|---:|---|
| Kali Linux | `192.168.158.128` | WAN / VMnet8 |
| FortiGate WAN | `192.168.158.130` | `port1` |
| FortiGate LAN | `10.10.0.1` | `port2` |
| Ubuntu SOC (Wazuh/Suricata) | `10.10.0.20` | LAN |
| FortiGate DMZ | `172.16.10.1` | `port3` |
| Windows Server 2022 + IIS | `172.16.10.10` | DMZ |

La WAN obtiene su dirección por DHCP de VMware; `192.168.158.130` es la dirección registrada en las evidencias, no una dirección que deba suponerse idéntica en cualquier equipo anfitrión. La ruta por defecto observada es `0.0.0.0/0` vía `192.168.158.2` por `port1`.

**Diferencia respecto al direccionamiento de referencia:** el enunciado de clase muestra una LAN `10.10.10.0/24`, mientras que el laboratorio realmente implementado y probado utiliza `10.10.0.0/24`. Para reproducir este repositorio se deben utilizar las direcciones reales de la tabla anterior y no mezclar ambas redes.

## 3. Interfaces y servicios de red

- **WAN (`port1`):** DHCP; dirección observada `192.168.158.130/24`. En el laboratorio se habilitaron PING, HTTPS y SSH para administración/pruebas. No se recomienda exponer la administración del firewall en una WAN de producción.
- **LAN (`port2`):** `10.10.0.1/24`. DHCP observado en el rango `10.10.0.100–10.10.0.200`, gateway `10.10.0.1`, DNS `1.1.1.1` y `8.8.8.8`.
- **DMZ (`port3`):** `172.16.10.1/24`. El servidor Windows utiliza `172.16.10.10/24` y gateway `172.16.10.1`.

La tabla de rutas capturada contiene:

- `0.0.0.0/0` vía `192.168.158.2`, `port1`.
- `10.10.0.0/24` directamente conectada a `port2`.
- `172.16.10.0/24` directamente conectada a `port3`.
- `192.168.158.0/24` directamente conectada a `port1`.

## 4. Políticas de firewall documentadas

Las políticas que aparecen en la evidencia del laboratorio son:

| ID | Nombre | Origen → destino | Servicio | Acción | NAT | Propósito |
|---:|---|---|---|---|---|---|
| 1 | `WAN-TO-DMZ-HTTP` | `KALI-WAN` (`192.168.158.128`) → `DMZ-WEB-SERVER` (`172.16.10.10`) | HTTP | ACCEPT | Deshabilitado | Permitir la prueba web desde Kali hacia IIS |
| 2 | `LAN-TO-WAN-` | LAN (`port2`) → WAN (`port1`), origen/destino `all` | ALL | ACCEPT | Habilitado | Permitir salida de la LAN a través del FortiGate |
| 3 | `WAN-TO-LAN-LAB` | `KALI-WAN` (`192.168.158.128`) → `UBUNTU-SOC` (`10.10.0.20`) | PING, SSH | ACCEPT | Deshabilitado | Excepción controlada para pruebas desde Kali hacia el SOC |

Las políticas registran tráfico (`logtraffic all`). En las capturas, la inspección SSL aparece como `no-inspection`; no se deben atribuir a estas reglas perfiles UTM, WAF o inspección profunda que no están demostrados.

### La excepción WAN → LAN del laboratorio

`WAN-TO-LAN-LAB` **no es una regla abierta a cualquier origen ni a cualquier destino**: limita el origen al objeto `KALI-WAN`, el destino a `UBUNTU-SOC` y los servicios a PING y SSH. Se habilitó deliberadamente para que Kali pudiera realizar determinadas pruebas controladas contra Ubuntu.

Es una excepción de laboratorio, no una política que se deba dejar automáticamente en producción. Fuera de la demostración debe deshabilitarse o retirarse si ya no se necesita.

Las capturas de Forward Traffic permiten comprobar el alcance real de esta excepción:

- `18-FortiGate-WAN-LAN-Ping-y-Scan-Denegado.png`: desde Kali se observa PING aceptado por `WAN-TO-LAN-LAB (3)`, mientras que varios intentos TCP hacia Ubuntu quedan en `Implicit Deny`.
- `19-FortiGate-WAN-LAN-SSH-y-Ping-Aceptados.png`: muestra sesiones PING y SSH aceptadas por la política 3 desde Kali hacia Ubuntu.

Estas pruebas no representan una regla WAN → LAN abierta: muestran la excepción específica y los demás puertos sujetos a la denegación implícita.

![PING permitido y otros intentos TCP denegados hacia Ubuntu](../07-Evidencias/18-FortiGate-WAN-LAN-Ping-y-Scan-Denegado.png)

![PING y SSH permitidos por WAN-TO-LAN-LAB](../07-Evidencias/19-FortiGate-WAN-LAN-SSH-y-Ping-Aceptados.png)


### Cómo se aplica el aislamiento de la DMZ

En la lista de políticas no aparece una regla que permita a `172.16.10.10` iniciar conexiones hacia la LAN ni una regla de salida DMZ → WAN. Los flujos no contemplados quedan sujetos al **Implicit Deny** del FortiGate.

Por eso, la DMZ tiene una ruta de red disponible a través del firewall, pero eso **no significa que tenga permiso para salir**: el enrutamiento y la autorización de tráfico son cosas distintas. Las pruebas registradas muestran denegaciones para intentos DMZ → LAN y para intentos de salida seleccionados desde la DMZ.

La captura `20-DMZ-Egreso-Implicit-Deny.png` complementa la prueba desde Windows: registra intentos originados en `172.16.10.10` hacia destinos externos y servicios como DNS/PING, con resultado `Deny` bajo `Implicit Deny`. Algunos registros muestran la etiqueta de aplicación `SVC-WAZUH-AGENT`; esa etiqueta no demuestra por sí sola que exista un agente Windows integrado al SOC actual ni que se haya establecido una conexión.

![Intentos de salida desde la DMZ denegados por FortiGate](../07-Evidencias/20-DMZ-Egreso-Implicit-Deny.png)


## 5. Integración de registros con Wazuh

FortiGate envía registros al SOC:

| Parámetro | Valor observado |
|---|---|
| Estado | Habilitado |
| Servidor Syslog | `10.10.0.20` (Ubuntu SOC) |
| Protocolo | UDP |
| Puerto | `514` |
| IP de origen | `10.10.0.1` |
| Facility | `local7` |
| Formato | `default` |

Configuración de referencia observada en la CLI:

```text
config log syslogd setting
    set status enable
    set server "10.10.0.20"
    set mode udp
    set port 514
    set facility local7
    set source-ip "10.10.0.1"
    set format default
end
```

La prueba de conectividad desde el FortiGate hacia Ubuntu utilizó:

```text
execute ping-options source 10.10.0.1
execute ping 10.10.0.20
```

La memoria de trabajo registra 5/5 respuestas y recepción de Syslog UDP/514 en Ubuntu. El proyecto utiliza Wazuh para centralizar y correlacionar estos eventos con los de Suricata. La configuración de los decoders/reglas de Wazuh se documenta en `03-Ubuntu-SOC/`.

## 6. Sincronización horaria

La sincronización NTP es necesaria para correlacionar los eventos del firewall, Suricata y Wazuh. En la transcripción de consola se observó `synchronized: yes` mediante:

```text
diagnose sys ntp status
```

Antes de repetir las pruebas, verificar la hora del FortiGate y de Ubuntu/Windows. No comparar cronologías si los relojes de los equipos no están sincronizados.

## 7. Pruebas realizadas y resultados

| Prueba | Origen | Destino | Resultado observado | Qué demuestra |
|---|---|---|---|---|
| HTTP a IIS | Kali `192.168.158.128` | `172.16.10.10:80` | HTTP `200 OK`; FortiGate ACCEPT por `WAN-TO-DMZ-HTTP` | Solo se publicó el servicio web probado |
| SMB | Kali | `172.16.10.10:445` | Timeout / Deny — Implicit Deny | SMB no quedó permitido desde WAN |
| RDP | Kali | `172.16.10.10:3389` | Timeout / Deny — Implicit Deny | RDP no quedó permitido desde WAN |
| Salida DMZ hacia WAN | Windows `172.16.10.10` | Destinos externos de prueba | Intentos seleccionados fallidos; logs Implicit Deny | No existe una política de salida DMZ → WAN para esos flujos |
| DMZ hacia LAN | Windows `172.16.10.10` | Ubuntu `10.10.0.20`, ICMP y TCP/22 | Ping y conexión TCP fallidos; 10 eventos Deny / Implicit Deny registrados el 07-DIC | La DMZ no pudo iniciar esos flujos hacia el SOC |

### Comandos de comprobación utilizados

**En Windows Server (PowerShell):**

```powershell
ipconfig
Get-Service W3SVC
Invoke-WebRequest -Uri http://172.16.10.10 -UseBasicParsing | Select-Object StatusCode, StatusDescription
ping 10.10.0.20
Test-NetConnection 10.10.0.20 -Port 22
```

La comprobación local de IIS devolvió `200 OK`. Las pruebas desde Windows hacia Ubuntu fallaron y quedaron reflejadas como denegaciones en el FortiGate.

**En Kali (terminal):**

```bash
curl -i http://172.16.10.10/
nc -vz -w 3 172.16.10.10 445
nc -vz -w 3 172.16.10.10 3389
```

HTTP respondió; SMB y RDP no completaron conexión. Las capturas de Kali y Forward Traffic permiten contrastar el resultado del cliente con la decisión del firewall.

## 8. Dónde consultar la evidencia en la interfaz web

- **Network → Interfaces:** comprobar `port1`, `port2` y `port3`.
- **Network → Static Routes:** comprobar la ruta por defecto y redes conectadas.
- **Policy & Objects → Firewall Policy:** revisar las tres políticas y el orden.
- **Log & Report → Forward Traffic:** filtrar por origen/destino y observar `Accept`, `Deny` y `Policy ID`.
- **Dashboard → FortiView:** consultar fuentes, destinos, amenazas y políticas observadas.

Las capturas están en [`07-Evidencias/`](../07-Evidencias/), junto con las evidencias del SOC.

![Interfaces WAN, LAN y DMZ](../07-Evidencias/04-FortiGate-Interfaces.png)

![Políticas de firewall](../07-Evidencias/05-FortiGate-Politicas.png)

![Configuración Syslog](../07-Evidencias/06-FortiGate-Syslog.png)

![FortiView: políticas aplicadas a la DMZ](../07-Evidencias/17-FortiView-DMZ-Policies.png)

## 9. Comandos CLI de consulta

Estos comandos son de lectura y sirven para comprobar el estado; no modifican la configuración:

```text
get system status
get system interface physical
get router info routing-table all
show firewall policy
show log syslogd setting
diagnose sys ntp status
```

## 10. Límites y decisiones de seguridad

- **No WAF/ModSecurity:** no forma parte del escenario final. No presentar IIS como protegido por un WAF.
- **No atribuir IPS a FortiGate:** la prevención inline demostrada en el proyecto corresponde a Suricata/NFQUEUE sobre el tráfico seleccionado hacia Ubuntu SOC.
- **LAN → WAN es amplia:** la política observada usa `all` → `all`, servicio `ALL` y NAT. Es una simplificación del laboratorio; en producción se aplicaría mínimo privilegio por origen, destino, servicio y necesidad.
- **WAN → LAN es una excepción de pruebas:** limitarla a Kali, Ubuntu y los servicios estrictamente necesarios; retirarla al terminar la práctica.
- **Administración por WAN:** HTTPS/SSH aparecen habilitados en la interfaz WAN de laboratorio. En producción, la administración debe limitarse a una red/interfaz de gestión o a orígenes administrativos autorizados.
- **La DMZ no está aislada por magia:** la separación se consigue con una interfaz/subred independiente y políticas del firewall. Aquí los flujos no permitidos se registran como `Implicit Deny`.
- **No incluir respaldos íntegros de FortiGate en el repositorio público:** pueden contener contraseñas cifradas, identificadores, datos de red y objetos históricos. Los respaldos de trabajo de diciembre incluyen objetos WAF antiguos y direcciones heredadas; no representan por sí solos la configuración final demostrada. Si se necesita compartir una configuración, generar una copia saneada y revisarla antes de publicarla.

---

**Conclusión:** FortiGate segmenta el laboratorio en WAN, LAN y DMZ, permite HTTP desde Kali al IIS de la DMZ y registra como `Implicit Deny` los intentos no autorizados de acceso a otros servicios y segmentos. Sus registros se remiten al SOC para correlación con Wazuh y Suricata.
