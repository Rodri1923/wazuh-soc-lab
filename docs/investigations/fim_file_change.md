# Alerta: cambios en archivo vigilado (FIM)
- Fecha/hora: 2026-12-16 01:04 UTC (prueba de laboratorio)
- Regla Wazuh (id, nivel): **554 (nivel 5)** archivo agregado; **550 (nivel 7)** checksum cambió; **553 (nivel 7)** archivo borrado
- Agente / host: lab-agent (ID 001), `location: syscheck`, modo `realtime`

## Qué pasó (1-2 líneas)
Se vigiló `/home/labuser/fim_test` con `<directories realtime="yes" check_all="yes" report_changes="yes">`. Dentro se creó `config.txt` (`version=1`), se modificó a `version=2 admin=true` y se borró; cada paso generó una alerta en ~1-4 s.

## Evidencia (campos reales de la alerta)
| Evento | Regla | Nivel | Campos clave |
|---|---|---|---|
| added | 554 | 5 | `syscheck.path=/home/labuser/fim_test/config.txt`, `md5_after=1da694c9...`, `size_after=10` |
| modified | 550 | 7 | `md5_before=1da694c9...` → `md5_after=ffa36fb5...`, `size 10→21`, `changed_attributes=[size,mtime,md5,sha1,sha256]`, `diff`: `< version=1` / `> version=2 admin=true` |
| deleted | 553 | 7 | `md5_after=ffa36fb5...` (último hash conocido), `size_after=21` |

Captura del dashboard: pendiente.

## Análisis: falso positivo o real, por qué
Cambio provocado a propósito (real, de laboratorio). En un caso real, el `diff` mostrando `admin=true` en un archivo de configuración sería la señal clave. `uname_after=root`: FIM dice **qué** cambió pero este modo no dice **quién** (no hay audit/whodata activado).

## Técnica MITRE
550 → T1565.001 (Stored Data Manipulation); 553 → T1070.004 (File Deletion) y T1485 (Data Destruction). 554 no trae técnica.

## Respuesta / mitigación
Comparar con el cambio autorizado, restaurar desde backup/versión conocida, revisar quién accedió (auth.log, `last`), rotar credenciales si es un archivo sensible.

## Cómo mejoraría la detección
- Activar `whodata="yes"` (requiere auditd) para saber usuario y proceso.
- Vigilar rutas críticas reales (`/etc`, `authorized_keys`, crons), no solo un directorio de prueba.
- El modo `realtime` depende de inotify: no cubre todo el árbol en directorios enormes.

## Captura
![alertas FIM](../img/3-fim.png)
