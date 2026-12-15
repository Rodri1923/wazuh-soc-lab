# Playbook: escritura Modbus no autorizada (OT)

Estado: **escrito, sin verificar en Wazuh real**. Reglas relacionadas: 100201, 100202, 100203 (`rules/ot_rules.xml`).
MITRE ICS: T0855 Unauthorized Command Message, T0836 Modify Parameter (confirmar en attack.mitre.org/matrices/ics).

## Por qué OT es distinto
Modbus/TCP no tiene autenticación: cualquiera que llegue al puerto 502 puede escribir. En OT la prioridad es
**seguridad física y disponibilidad**, así que "aislar y apagar" puede ser peor que el ataque. Se coordina con el operador de planta.

## 1. Detección y análisis
- ¿La IP origen está en la lista de autorizados? ¿Es un equipo nuevo legítimo (mantenimiento) o desconocido?
- ¿Qué registro se escribió y con qué valor? ¿Está fuera de rango? (100202)
- ¿Es una ráfaga? (100203 sugiere automatización/herramienta, no un operador)
- ¿Coincide con una ventana de mantenimiento aprobada?

## 2. Contención (con el operador, no solo)
- Pasar el proceso a modo manual/seguro si el valor puede dañar el equipo.
- Bloquear la IP en el firewall entre IT y OT; no cortar la red OT entera sin evaluar el impacto.

## 3. Erradicación y recuperación
- Restaurar la consigna correcta y verificar contra el valor de diseño.
- Segmentar: solo el HMI/SCADA autorizado habla Modbus con el PLC. Revisar cómo llegó el atacante a esa red.

## 4. Post-incidente
- Actualizar la lista de hosts autorizados, revisar umbrales, documentar el tiempo de detección.
