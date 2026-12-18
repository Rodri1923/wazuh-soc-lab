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
| `docs/` | Investigaciones, playbooks y mapeo MITRE |

## Evidencia
Capturas reales del dashboard de Wazuh v4.14.11 sobre el lab.

**Agente `lab-agent` activo**
![agente](docs/img/1-agente.png)

**Fuerza bruta SSH**: 33 alertas, 33 fallos de autenticación y 0 éxitos. Ver [investigación](docs/investigations/ssh_brute_force.md).
![ssh dashboard](docs/img/2-ssh-bruteforce.png)
![ssh eventos](docs/img/2b-ssh-eventos.png)

**FIM**: archivo agregado (554), modificado (550) y borrado (553). Ver [investigación](docs/investigations/fim_file_change.md).
![fim](docs/img/3-fim.png)

**MITRE ATT&CK** de las alertas generadas
![mitre](docs/img/4-mitre.png)

## Aviso
Todo corre en una red local aislada, contra máquinas propias. Nada de esto se debe usar contra sistemas ajenos.
