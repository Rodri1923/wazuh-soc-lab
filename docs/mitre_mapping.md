# Mapeo a MITRE

| Regla / alerta | Técnica | Nota |
|---|---|---|
| SSH fuerza bruta (reglas nativas de Wazuh) | T1110 Brute Force | Verificar el ID exacto en el dashboard |
| FIM (syscheck) | T1565 / T1070 según el caso | Depende de qué archivo se toque |
| 100201 escritura Modbus no autorizada | ICS T0855 Unauthorized Command Message | |
| 100202 consigna fuera de rango | ICS T0836 Modify Parameter | |

Los IDs de técnica de ICS deben revisarse contra attack.mitre.org/matrices/ics antes de la entrevista.
