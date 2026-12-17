#!/bin/bash
sed -i "s|<address>.*</address>|<address>${WAZUH_MANAGER:-wazuh.manager}</address>|" /var/ossec/etc/ossec.conf
# El agente no vigila auth.log por defecto: sin esto la fuerza bruta SSH es invisible
grep -q "/var/log/auth.log" /var/ossec/etc/ossec.conf || \
  sed -i '0,/<\/ossec_config>/s##  <localfile>\n    <log_format>syslog</log_format>\n    <location>/var/log/auth.log</location>\n  </localfile>\n</ossec_config>#' /var/ossec/etc/ossec.conf
# FIM: directorio de prueba vigilado en tiempo real, con diff del contenido
mkdir -p /home/labuser/fim_test && chown labuser /home/labuser/fim_test
grep -q "fim_test" /var/ossec/etc/ossec.conf || \
  sed -i '0,/<syscheck>/s##<syscheck>\n    <directories realtime="yes" check_all="yes" report_changes="yes">/home/labuser/fim_test</directories>#' /var/ossec/etc/ossec.conf
# Log de auditoria JSON del SCADA (llega desde el host, ver docs/scada_integration.md)
touch /var/log/scada_audit.json
grep -q "scada_audit.json" /var/ossec/etc/ossec.conf || \
  sed -i '0,/<\/ossec_config>/s##  <localfile>\n    <log_format>json</log_format>\n    <location>/var/log/scada_audit.json</location>\n  </localfile>\n</ossec_config>#' /var/ossec/etc/ossec.conf
rsyslogd 2>/dev/null
/usr/sbin/sshd
/var/ossec/bin/wazuh-control start
tail -F /var/ossec/logs/ossec.log /var/log/auth.log
