# Resolución de incidencia — reasignación de interfaces VMware

**Fecha:** 5 de diciembre de 2026  
**Responsable:** Luis Menacho  
**Entorno:** VMware Workstation · FortiGate-VM64 · FortiOS 7.4.12 build 2902

## Impacto

Tras incorporar una tercera NIC virtual para la DMZ, FortiGate inició con `port1` en modo DHCP pero sin dirección IPv4 (`0.0.0.0`). La administración mediante SSH dejó de estar disponible. Las interfaces estáticas LAN y DMZ conservaban sus direcciones configuradas, aunque la asociación con las redes VMware había cambiado.

![Estado inicial: WAN sin dirección DHCP](../07-Evidencias/21-VMware-WAN-Sin-DHCP.png)

## Diagnóstico

Se comprobó que el NAT y el DHCP de VMnet8 estaban activos. Renovar DHCP y reiniciar el servicio VMware DHCP no recuperó la conectividad. El análisis pasó de la configuración IP a la identificación de las NIC virtuales.

En la consola de FortiGate:

```text
get system interface physical
diagnose netlink interface list port1
diagnose netlink interface list port2
diagnose netlink interface list port3
```

En PowerShell del anfitrión, se inspeccionaron las entradas `ethernet*` del archivo `.vmx` mediante `Select-String`. Al comparar sus direcciones MAC con las informadas por FortiGate se identificó el desplazamiento:

| Adaptador VMware | Red | Controlador / slot PCI inicial | Sufijo MAC | Puerto durante el fallo | Puerto esperado |
|---|---|---|---|---|---|
| ethernet0 | VMnet8 | VMXNET3 / 160 | CD | port2 | port1 |
| ethernet1 | VMnet2 | VMXNET3 / 192 | D7 | port3 | port2 |
| ethernet2 | VMnet3 | E1000 / 32 | E1 | port1 | port3 |

![Identificación de port1 y port2 mediante MAC durante el fallo](../07-Evidencias/22-VMware-Diagnostico-MAC.png)

La evidencia es consistente con un cambio en el orden de enumeración PCI al añadir una NIC de tipo E1000. No se aisló experimentalmente el efecto del controlador respecto al slot PCI. La MAC sirvió como identificador estable: no fue necesario modificarla.

## Corrección aplicada

1. Apagar FortiGate y cerrar VMware Workstation.
2. Crear una copia de seguridad del archivo `.vmx`.
3. Cambiar exclusivamente el controlador de `ethernet2` de `e1000` a `vmxnet3`.
4. Retirar la entrada `ethernet2.pciSlotNumber = "32"` para permitir la reasignación por VMware.
5. Mantener `ethernet2.vnet = "VMnet3"` y conservar las MAC y los adaptadores existentes.

Extracto del cambio aplicado (no es un archivo VMX completo):

```diff
- ethernet2.virtualDev = "e1000"
- ethernet2.pciSlotNumber = "32"
+ ethernet2.virtualDev = "vmxnet3"
```

La corrección se realizó sobre una VM apagada y respaldada. Es específica de la incidencia descrita; en otras instalaciones se debe diagnosticar primero la asociación real entre interfaces y redes.

## Validación y recuperación

| Interfaz | Red recuperada | IPv4 | Sufijo MAC |
|---|---|---|---|
| port1 | VMnet8 / WAN | `192.168.158.130/24` (DHCP) | CD |
| port2 | VMnet2 / LAN | `10.10.0.1/24` | D7 |
| port3 | VMnet3 / DMZ | `172.16.10.1/24` | E1 |

![Estado posterior: direccionamiento correcto y correspondencia de puertos](../07-Evidencias/23-VMware-Interfaces-Recuperadas.png)

Se recuperó el acceso SSH y se verificó HTTPS TCP/443 desde el anfitrión. Las tres interfaces reportaron enlace virtual de 10 Gbps y ausencia de errores RX/TX en la consulta. La asociación y las direcciones se conservaron tras `execute reboot`; las pruebas del 6 de diciembre confirmaron la operatividad del entorno después de apagarlo completamente. Las velocidades son características del enlace virtual, no mediciones de rendimiento físico.

## Resultado

La recuperación permitió continuar el despliegue de la DMZ sin reinstalar FortiGate ni alterar sus políticas. El caso evidencia diagnóstico por capas, identificación de hardware virtual, control de cambios, respaldo y validación posterior.

[Volver a FortiGate](./README.md) · [Arquitectura](../01-Infraestructura/README.md)
