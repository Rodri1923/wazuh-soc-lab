# SCADA (v20-scada, modo simulador) -> Wazuh con eventos en vivo

Verificado el 2026-12-16: el gateway [v20-scada](https://github.com/Rodri1923/v20-scada) en modo simulador escribe un log JSON de auditoría, el agente `lab-agent` lo lee y las reglas OT 100200-100204 disparan con eventos reales (no con `wazuh-logtest`).

## Flujo
```
curl/navegador -> gateway v20-scada (sim) --AUDIT_LOG--> scada_audit.json (host)
   -> tail -F | docker exec -i lab-agent 'cat >>' /var/log/scada_audit.json
   -> agente Wazuh (<localfile> json) -> manager (rules/ot_rules.xml) -> alerts.json / dashboard
```

## Qué cambió en el SCADA (rama `feat/audit-jsonl` de v20-scada)
- `src/auditlog.ts`: cada entrada de auditoría también sale como una línea JSON a la ruta de `AUDIT_LOG` (opcional; sin la variable no cambia nada).
- Los comandos al LOGO! salen como `event: modbus_write` con `src_ip`, `register`, `value`, `setpoint_status` (`ok` / `out_of_range`). Login y accesos sin token salen como `scada_auth`.
- 3 tests nuevos (`test/auditlog.test.ts`).

## Cómo reproducirlo
```bash
# en el SCADA
AUDIT_LOG=$HOME/scada-sim/audit/scada_audit.json PORT=18443 npx tsx src/server.ts
# puente host -> contenedor (el log vive en el host, el agente en Docker)
tail -n0 -F $HOME/scada-sim/audit/scada_audit.json | docker exec -i lab-agent sh -c 'cat >> /var/log/scada_audit.json'
```
`lab/agent-entrypoint.sh` ahora crea `/var/log/scada_audit.json` y lo registra como `<localfile>` JSON.

## Resultado (4 comandos + ráfaga, login operator)
| Origen | Comando | Evento | Alerta |
|---|---|---|---|
| 127.0.0.1 (autorizada) | consigna 30 Hz | ok | 100200 (nivel 3) |
| 127.0.0.1 (autorizada) | consigna 500 Hz | out_of_range | 100202 (nivel 8) |
| 192.168.1.75 (no autorizada) | consigna 30 Hz | ok | 100201 (nivel 10) |
| 192.168.1.75 (no autorizada) | consigna 500 Hz | out_of_range | 100204 (nivel 13) |
| 192.168.1.75, 9 comandos en pocos segundos | consigna 20 Hz | ok | 100203 (nivel 12, ráfaga) |

Visto en `/var/ossec/logs/alerts/alerts.json` del manager. Captura del dashboard (Threat Hunting > Events, 2026-12-17, con las reglas 100200 a 100204 y sus niveles): ![Alertas OT en el dashboard](img/scada_ot_alertas_dashboard.png)

En la captura también aparece la regla 504 ("agent disconnected", 07:58 del 17/12): el agente se desconectó cuando la Mac quedó inactiva; no tiene que ver con las reglas OT.

## Límites (para contarlo honesto en la entrevista)
- `src_ip` es la IP del cliente HTTP del gateway, no una IP Modbus: en este diseño nadie habla Modbus directo, el gateway es el único que escribe al LOGO!. La regla detecta "quién mandó el comando", no tráfico Modbus de red.
- `out_of_range` significa que el gateway **bloqueó** el comando (validación 5-50 Hz); el equipo nunca recibió ese valor.
- Los registros (`40001`...) son una convención del lab; el mapa real del LOGO!/V20 todavía está pendiente en el SCADA.
- La lista `ot_authorized_hosts` incluye 127.0.0.1 solo para este test; la IP de la Mac en la LAN hizo de "atacante".
- El puente `tail | docker exec` es de laboratorio. En una instalación real el agente corre en el mismo host que el SCADA y lee el archivo directo.
- Los cambios de `agent-entrypoint.sh` se probaron aplicando el mismo bloque en el contenedor vivo, no reconstruyendo la imagen.
