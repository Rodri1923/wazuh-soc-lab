# Plan del lab

Regla: solo se marca como hecho lo que se corrió y se vio funcionando.

## Fase 1: base SIEM
- [ ] Levantar Wazuh single-node con Docker (`scripts/setup.sh`)
- [ ] Entrar al dashboard y registrar un agente
- [ ] Fuerza bruta SSH -> alerta -> investigación
- [ ] FIM (cambio en un archivo vigilado) -> alerta -> investigación
- [ ] Escaneo con nmap -> qué se ve y qué no (límites de detección)

## Fase 2: OT
- [ ] Hacer que el SCADA (v20-scada, modo simulador) escriba un log JSON de auditoría
- [x] Validación estática de `rules/ot_rules.xml` con `tests/validate_rules.py` (no es wazuh-logtest)
- [ ] Cargar `rules/ot_rules.xml` y probar con `wazuh-logtest`
- [ ] Escritura Modbus desde IP no autorizada -> alerta
- [ ] Consigna fuera de rango -> alerta
- [ ] Escaneo al puerto 502 (requiere Suricata o log de firewall)

## Fase 3: cierre
- [ ] Capturas en cada investigación
- [ ] Guía de estudio revisada
