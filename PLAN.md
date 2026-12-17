# Plan del lab

Regla: solo se marca como hecho lo que se corrió y se vio funcionando.

## Fase 1: base SIEM
- [x] Levantar Wazuh single-node con Docker (`scripts/setup.sh`) — v4.14.11 sobre Colima (macOS arm64, 5 GB a la VM); manager, indexer y dashboard (HTTP 302) arriba
- [x] Registrar un agente — `lab-agent` (ID 001, contenedor Ubuntu con sshd, `lab/`) Active
- [x] Entrar al dashboard https://localhost con login y ver alertas SSH (confirmado por Rodrigo en el chat del proyecto: Threat Hunting, `data.srcip: 172.18.0.6`, 33 alertas; yo no lo vi ni tengo la captura en disco)
- [x] Fuerza bruta SSH -> alerta -> investigación (`docs/investigations/ssh_brute_force.md`; alertas 5712/5551 nivel 10 vistas en alerts.json e indexer; captura en `docs/img/scada_ot_alertas_dashboard.png`)
- [x] FIM (cambio en un archivo vigilado) -> alerta -> investigación (`docs/investigations/fim_file_change.md`; reglas 554/550/553 vistas en alerts.json)
- [x] Escaneo con nmap -> qué se ve y qué no (`docs/investigations/nmap_scan.md`; 0 alertas: Wazuh solo no ve escaneos de red)

## Fase 2: OT
- [x] SCADA (v20-scada, modo simulador) escribe log JSON de auditoría -> agente -> reglas 100200-100204 disparan con eventos en vivo (2026-12-16, ver `docs/scada_integration.md`; captura en `docs/img/scada_ot_alertas_dashboard.png`)
- [x] Validación estática de `rules/ot_rules.xml` con `tests/validate_rules.py` (no es wazuh-logtest)
- [x] Cargar `rules/ot_rules.xml` y probar con `wazuh-logtest` — 5/5 casos de `scada_audit.jsonl` OK con logtest tras agregar 100204
- [x] Escritura Modbus desde IP no autorizada -> alerta (100201, nivel 10; ráfaga 100203 nivel 12 al 8.º evento; verificado con logtest y también con eventos en vivo del SCADA simulador)
- [x] Consigna fuera de rango -> alerta (100202, nivel 8, desde IP autorizada; verificado con logtest y en vivo)
- [ ] Escaneo al puerto 502 (requiere Suricata o log de firewall)

## Fase 3: cierre
- [ ] Capturas en cada investigación
- [ ] Guía de estudio revisada

## Hallazgos
- 100201 y 100202 son hermanas hijas de 100200 y Wazuh evalúa solo la primera que matchea: IP no autorizada + fuera de rango solo daba 100201. Resuelto con 100204 (hija de 100201, nivel 13), verificado con logtest.
- La regla `1` (decoder JSON base) aparece en todo trace de logtest; ignorarla al comparar con `expect` en `tests/samples/scada_audit.jsonl`.
- v5.0.0 de wazuh-docker es rc y cambió el layout (sin generador de certs): usar v4.14.11.
- El agente Linux del contenedor no vigila `/var/log/auth.log` por defecto: sin `<localfile>` la fuerza bruta SSH no genera alertas. Corregido en `lab/agent-entrypoint.sh`.
- La imagen `wazuh-lab-agent` vieja (entrypoint de 246 bytes, sin auth.log/FIM) y el contenedor salía con 126; se reconstruyó la imagen, se recreó el contenedor y hubo que borrar el agente 001 del manager (nombre duplicado). Ahora es el agente 002.
