# Escaneo nmap contra lab-agent: qué se ve y qué no
- Fecha/hora: 2026-12-16 01:05 UTC (laboratorio)
- Comando: `nmap -sS -sV -p 1-1000 -T4 lab-agent` y `nmap -sT -p 1-200 lab-agent` desde 172.18.0.6 (misma red Docker)
- Agente / host: lab-agent (ID 001)

## Qué pasó (1-2 líneas)
nmap encontró 22/tcp abierto y la versión (OpenSSH 8.9p1 Ubuntu), 999 puertos cerrados, en 0,42 s. **Wazuh generó 0 alertas nuevas.**

## Evidencia
- Alertas nuevas en `alerts.json` durante el escaneo: **0**.
- Único rastro en el host: dos líneas en `/var/log/auth.log` (`error: kex_exchange_identification: Connection closed by remote host`) del sondeo de versión (`-sV`) contra sshd. Ninguna regla las convirtió en alerta.
- Un `-sS` (SYN) puro ni siquiera completa la conexión, así que sshd no registra nada.

## Análisis: falso positivo o real, por qué
Reconocimiento real, pero **invisible** para Wazuh. Wazuh es un HIDS: ve logs y archivos del host, no el tráfico de red. Un escaneo de puertos no deja logs de aplicación salvo que el servicio escaneado se queje.

## Técnica MITRE
T1046 Network Service Discovery (no detectada).

## Respuesta / mitigación
No hay alerta que atender: es una brecha de detección, no un incidente. Exponer solo lo necesario, limitar el origen con firewall.

## Cómo mejoraría la detección
- IDS de red (Suricata/Zeek) en el segmento, con sus alertas enviadas a Wazuh.
- Logs de firewall (conexiones denegadas/rechazadas) ingestados en Wazuh con reglas de umbral por IP origen.
- Reglas sobre `kex_exchange_identification` (muchas en poco tiempo desde una IP) como señal débil de sondeo.
- Límite de este test: escaneo desde la misma red Docker, sin firewall ni Suricata; no se probó `-sT` completo con alertas porque no hubo ninguna.
