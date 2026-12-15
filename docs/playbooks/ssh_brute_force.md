# Playbook: fuerza bruta SSH

Estado: **escrito, sin verificar en Wazuh real**. Los IDs de regla nativos se confirman en el dashboard.
Marco: NIST SP 800-61 (preparación, detección y análisis, contención/erradicación/recuperación, post-incidente).
MITRE: T1110 Brute Force.

## 1. Detección y análisis
Alerta típica: muchos "authentication failed" de sshd desde la misma IP en poco tiempo.
Preguntas de triage:
- ¿Cuántos intentos, en cuánto tiempo, contra qué usuarios? (root/admin = ataque genérico; usuario real = más grave)
- ¿La IP es interna o externa? ¿Es un escáner conocido o un usuario que olvidó la clave?
- **¿Hubo algún login exitoso desde esa IP después de los fallos?** Es la pregunta clave: cambia todo de "intento" a "compromiso".
Dónde mirar: dashboard (Threat Hunting, filtrar por `agent.name` y `data.srcip`) y `/var/log/auth.log` en el host.

## 2. Contención
- Si hubo login exitoso: aislar el host de la red, revocar sesiones y claves, no apagar (se pierde evidencia en memoria).
- Si solo hubo intentos: bloquear la IP en firewall (Wazuh active-response puede hacerlo automático; en prod se revisa antes).

## 3. Erradicación y recuperación
- Deshabilitar login por password y root en `sshd_config`, usar claves; fail2ban o similar; rotar credenciales expuestas.
- Si hubo compromiso: buscar persistencia (cron, `authorized_keys`, usuarios nuevos) y reconstruir desde imagen limpia.

## 4. Post-incidente
- ¿Por qué SSH estaba expuesto? ¿Se alertó a tiempo? Ajustar umbral de la regla si hubo ruido.
