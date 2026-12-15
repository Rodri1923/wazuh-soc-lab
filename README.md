# wazuh-soc-lab

Laboratorio casero de SOC con **Wazuh** (SIEM/XDR open source): detección de ataques comunes en Linux
y de eventos propios de un entorno industrial (OT/SCADA, Modbus), mapeados a MITRE ATT&CK.

> Estado: en construcción. Ver [PLAN.md](PLAN.md) para el avance real y qué está verificado.

## Objetivo
1. Levantar Wazuh (manager + indexer + dashboard) con Docker y conectar al menos un agente.
2. Generar ataques controlados (fuerza bruta SSH, cambios de archivos, escaneo con nmap) y ver la alerta.
3. Investigar cada alerta como lo haría un analista N1/N2 y dejarlo documentado en `docs/investigations/`.
4. Escribir reglas propias para OT (escritura Modbus desde IP no autorizada, consigna fuera de rango).

## Estructura
| Carpeta | Qué hay |
|---|---|
| `scripts/` | Setup reproducible del lab |
| `rules/` | Reglas y listas propias de Wazuh |
| `docs/investigations/` | Una nota por alerta investigada |
| `docs/` | Guía de estudio y mapeo MITRE |

## Aviso
Todo corre en una red local aislada, contra máquinas propias. Nada de esto se debe usar contra sistemas ajenos.
