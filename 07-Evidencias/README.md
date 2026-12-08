
# Evidencias del laboratorio — Silver Comets

Esta sección reúne los resultados obtenidos durante
la implementación y validación del proyecto Tráfico Fantasma.

## Resultados de las pruebas

| Prueba | Resultado |
|---|---|
| Integración FortiGate y Wazuh | Exitosa |
| Integración Suricata y Wazuh | Exitosa |
| Firmas IDS personalizadas | 6 firmas |
| Correlación de eventos | 2 sesiones correlacionadas |
| Active Response | Bloqueo temporal y recuperación |
| Análisis PCAP | 4724 paquetes |
| Comparación de firmas IDS | 17 alertas |
| Suricata IPS | 15 bloqueos registrados |
| Segmentación DMZ | ICMP y SSH denegados |
| FortiView | Visualización de tráfico |
| Scripts del repositorio | 8 validados sintácticamente |

## Organización de las evidencias

1. Infraestructura.
2. Suricata IDS.
3. Wazuh.
4. Active Response.
5. Análisis PCAP.
6. Suricata IPS.
7. FortiGate y DMZ.
8. Demostración del proyecto.

## Comparación de reglas

Consultar [comparacion-final.txt](./comparacion-final.txt).

## Consideraciones

Las pruebas fueron realizadas dentro de un laboratorio
académico autorizado.

El IPS fue validado para tráfico ICMP seleccionado hacia
Ubuntu SOC, mediante NFQUEUE.

La instalación integral en una máquina virtual nueva
permanece pendiente de validación.

Las capturas serán incorporadas progresivamente
por los integrantes de Silver Comets.
