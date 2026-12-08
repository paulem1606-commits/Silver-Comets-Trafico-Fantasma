# Evidencias del laboratorio — Silver Comets

Esta sección reúne las capturas y resultados de las pruebas del proyecto Tráfico Fantasma.

## Índice de capturas

Consultar el [Índice de capturas](./INDICE-CAPTURAS.md), que describe qué demuestra cada imagen, la etapa del laboratorio y las limitaciones de interpretación.

Todas las imágenes están almacenadas directamente en esta carpeta. No es necesario crear subcarpetas para incorporarlas a GitHub.

## Resultados documentados

| Prueba | Resultado documentado |
|---|---|
| Integración FortiGate y Wazuh | Eventos de FortiGate visibles en Wazuh |
| Integración Suricata y Wazuh | Alertas de Suricata y eventos de FortiGate visibles en Wazuh |
| Firmas IDS personalizadas | 6 firmas |
| Active Response | Bloqueo temporal y recuperación documentados |
| Análisis PCAP | 4,724 paquetes en la captura de comparación |
| Comparación de firmas IDS | 17 alertas en la comparación documentada |
| Suricata IPS | 15 acciones `blocked` registradas en la prueba ICMP seleccionada |
| Segmentación DMZ | Intentos DMZ → LAN denegados por FortiGate |
| WAN → LAN de laboratorio | PING y SSH seleccionados permitidos; otros intentos TCP denegados |
| DMZ → WAN | Intentos seleccionados registrados como `Implicit Deny` |
| FortiView | Fuentes, destinos, amenazas y políticas visualizados |

## Comparación de reglas

Consultar [comparacion-final.txt](./comparacion-final.txt).

## Alcance y cautelas

- Las pruebas se realizaron dentro de un laboratorio académico autorizado.
- El IPS se validó para tráfico ICMP seleccionado hacia Ubuntu SOC mediante NFQUEUE; no representa IPS inline para toda la red.
- `WAN-TO-LAN-LAB` es una excepción de laboratorio limitada a Kali, Ubuntu SOC y PING/SSH; no es una política WAN → LAN abierta.
- Los registros de `Implicit Deny` muestran intentos denegados, no conexiones completadas.
- Las pruebas LAN históricas y WAN/DMZ final tienen direccionamientos y fechas diferentes. No deben sumarse como si fueran una única ejecución.
- La instalación integral en una máquina virtual nueva permanece pendiente de validación.
- Algunas capturas muestran direcciones IP privadas y nombres de aplicaciones. Mantener el repositorio privado mientras el equipo revisa qué información desea publicar.
