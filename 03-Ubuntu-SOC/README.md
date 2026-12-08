# Ubuntu SOC - Silver Comets

## Entorno de referencia

- Ubuntu 24.04.3 LTS
- Docker 29.1.3
- Docker Compose 2.40.3
- Python 3.12.3
- Wazuh 4.14.8
- Suricata 7.0.3

## Requisitos

- Maquina virtual independiente.
- 4 nucleos de CPU como minimo.
- 8 GB de RAM como minimo.
- 50 GB de almacenamiento como minimo.
- Internet para descargar dependencias e imagenes.
- Red de laboratorio autorizada.

## Direccionamiento de referencia

Ubuntu SOC: 10.10.0.20/24
FortiGate LAN: 10.10.0.1
Interfaz Ubuntu: ens33
Kali WAN: 192.168.158.128

## Orden de implementacion

1. Verificar los requisitos.
2. Desplegar Wazuh single-node.
3. Generar certificados propios.
4. Configurar credenciales nuevas.
5. Desplegar Suricata IDS mediante Docker.
6. Descargar reglas ET Open.
7. Incorporar las reglas personalizadas.
8. Configurar la recepcion Syslog.
9. Integrar los registros EVE JSON.
10. Instalar y registrar el agente Ubuntu.
11. Configurar Active Response.
12. Validar el IDS y el SIEM.
13. Preparar la prueba IPS mediante NFQUEUE.

## Advertencias

Los instaladores deben utilizarse en una maquina
virtual nueva, no sobre un SOC existente.

Las direcciones IP, interfaz de red e ID del agente
deben coincidir con el laboratorio implementado.

No se distribuyen contrasenas, claves privadas,
certificados originales ni datos de autenticacion.

## Referencias

https://github.com/wazuh/wazuh-docker

https://documentation.wazuh.com/

https://docs.suricata.io/

## Estado

Configuraciones recuperadas de un laboratorio funcional.
Despliegue completo desde cero pendiente de validacion.
