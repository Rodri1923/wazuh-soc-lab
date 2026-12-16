# Alerta: fuerza bruta SSH contra lab-agent
- Fecha/hora: 2026-12-16 00:58 UTC (ataque de laboratorio, 13 intentos en ~40 s)
- Regla Wazuh (id, nivel): **5712 (nivel 10)** "sshd: brute force trying to get access to the system. Non existent user." (frequency 8) y **5551 (nivel 10)** "PAM: Multiple failed logins in a small period of time."
- Agente / host: lab-agent (ID 001), origen 172.18.0.6 (contenedor atacante descartable), `location: /var/log/auth.log`

## Qué pasó (1-2 líneas)
Un contenedor probó contraseñas incorrectas por SSH con usuarios genéricos (root, admin, test, oracle, ubuntu, pi, guest) y con el usuario real `labuser`. Wazuh escaló de alertas sueltas (nivel 5) a alerta de fuerza bruta (nivel 10) al 8.º fallo.

## Evidencia (alertas reales de `alerts.json`, 33 indexadas para esa IP)
| Regla | Nivel | Cant. | Qué es |
|---|---|---|---|
| 5710 | 5 | 13 | login con usuario inexistente |
| 5503 | 5 | 12 | PAM: login fallido |
| 5760 | 5 | 6 | sshd: autenticación fallida (usuario existente) |
| 5712 | 10 | 1 | fuerza bruta SSH (usuario inexistente) |
| 5551 | 10 | 1 | PAM: múltiples fallos en poco tiempo |

Campos útiles: `data.srcip`, `data.srcuser` (vacío en 5503/5760), `agent.name`, `rule.mitre.id`, `location`.
Captura del dashboard: pendiente (no la tomé; ver Threat Hunting filtrando `data.srcip: 172.18.0.6`).

## Análisis: falso positivo o real, por qué
Real (simulado). Muchos fallos desde una sola IP, usuarios de diccionario, ritmo de ~3 s por intento. Faltó chequear login exitoso posterior: en este lab no hubo ninguno (todas las claves eran erróneas), pero en un caso real sería la pregunta clave.

## Técnica MITRE
T1110 Brute Force (5712, 5551); T1110.001 Password Guessing y T1021.004 SSH (5710, 5760, 5503).

## Respuesta / mitigación
Bloquear la IP origen, deshabilitar login por password y root en `sshd_config`, usar claves, fail2ban. Active-response de Wazuh podría bloquear automático (no configurado en este lab).

## Cómo mejoraría la detección
- **Límite que descubrí:** el agente Linux del contenedor NO monitorea `/var/log/auth.log` por defecto; sin un `<localfile>` para ese archivo el ataque pasó invisible (0 alertas). Corregido en `lab/agent-entrypoint.sh`.
- La alerta de nivel 10 tarda hasta el 8.º fallo; un atacante lento (1 intento cada minuto) no la dispara.
- Correlacionar fallos con un login exitoso posterior desde la misma IP.

## Captura
![dashboard SSH](../img/2-ssh-bruteforce.png)
