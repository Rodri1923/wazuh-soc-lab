# Plan del lab

Regla: solo se marca como hecho lo que se corrió y se vio funcionando.

## Fase 1: base SIEM
- [x] Levantar Wazuh single-node con Docker (`scripts/setup.sh`) — v4.14.11 sobre Colima (macOS arm64, 5 GB a la VM); manager, indexer y dashboard (HTTP 302) arriba
- [x] Registrar un agente — `lab-agent` (ID 001, contenedor Ubuntu con sshd, `lab/`) Active
- [ ] Entrar al dashboard https://localhost y ver el agente (solo verifiqué HTTP 302, no el login)
- [ ] Fuerza bruta SSH -> alerta -> investigación
- [ ] FIM (cambio en un archivo vigilado) -> alerta -> investigación
- [ ] Escaneo con nmap -> qué se ve y qué no (límites de detección)

## Fase 2: OT
- [ ] Hacer que el SCADA (v20-scada, modo simulador) escriba un log JSON de auditoría
- [x] Validación estática de `rules/ot_rules.xml` con `tests/validate_rules.py` (no es wazuh-logtest)
- [x] Cargar `rules/ot_rules.xml` y probar con `wazuh-logtest` — 4/5 casos de `scada_audit.jsonl` OK; `unauthorized_and_out_of_range` NO dispara 100202 (hermanas: gana la primera que matchea). Ver hallazgo abajo
- [x] Escritura Modbus desde IP no autorizada -> alerta (100201, nivel 10; ráfaga 100203 nivel 12 al 8.º evento; verificado con logtest, no con evento real)
- [x] Consigna fuera de rango -> alerta (100202, nivel 8, desde IP autorizada; verificado con logtest)
- [ ] Escaneo al puerto 502 (requiere Suricata o log de firewall)

## Fase 3: cierre
- [ ] Capturas en cada investigación
- [ ] Guía de estudio revisada

## Hallazgos
- 100201 y 100202 son hijas hermanas de 100200: si una IP no autorizada escribe fuera de rango, solo dispara 100201 y se pierde el dato de consigna. Pendiente: regla combinada (p.ej. 100204, nivel 13) o reordenar.
- La regla `1` (decoder JSON base) aparece en todo trace de logtest; ignorarla al comparar con `expect` en `tests/samples/scada_audit.jsonl`.
- v5.0.0 de wazuh-docker es rc y cambió el layout (sin generador de certs): usar v4.14.11.
