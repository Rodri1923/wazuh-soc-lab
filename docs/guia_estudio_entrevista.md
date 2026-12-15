# Guía de estudio (entrevista SOC)

Responder siempre con lo que realmente se hizo en el lab. Si no se corrió, no se afirma.

## Preguntas que probablemente hagan
1. ¿Qué es un SIEM y qué hace Wazuh? (recolecta logs, normaliza con decoders, aplica reglas, genera alertas)
2. ¿Cómo se conecta un agente al manager? ¿Qué puertos usa?
3. ¿Cómo detectaste fuerza bruta SSH? ¿Qué regla saltó, qué nivel, qué campos miraste?
4. ¿Qué es FIM y cuándo da falsos positivos?
5. ¿Qué NO pudiste detectar con nmap y por qué? (sin IDS de red o log de firewall, un escaneo no deja rastro en el host)
6. Escribí/explicá una regla propia: if_sid, level, frequency/timeframe, same_field.
7. ¿Qué es MITRE ATT&CK y cómo lo usás al triagear?
8. ¿Qué cambia en OT respecto de IT? (disponibilidad primero, protocolos sin autenticación como Modbus, no se puede parchear fácil)

## Playbooks (estudiar)
- `docs/playbooks/ssh_brute_force.md`: saber la pregunta clave (¿hubo login exitoso?) y las 4 fases de NIST 800-61.
- `docs/playbooks/ot_unauthorized_modbus_write.md`: saber por qué en OT no se aísla/apaga a ciegas y por qué Modbus no tiene autenticación.

## Respuesta modelo, a completar con la experiencia real
(llenar después de cada investigación)
