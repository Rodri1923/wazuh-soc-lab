#!/bin/bash
sed -i "s|<address>.*</address>|<address>${WAZUH_MANAGER:-wazuh.manager}</address>|" /var/ossec/etc/ossec.conf
# El agente no vigila auth.log por defecto: sin esto la fuerza bruta SSH es invisible
grep -q "/var/log/auth.log" /var/ossec/etc/ossec.conf || \
  sed -i '0,/<\/ossec_config>/s##  <localfile>\n    <log_format>syslog</log_format>\n    <location>/var/log/auth.log</location>\n  </localfile>\n</ossec_config>#' /var/ossec/etc/ossec.conf
rsyslogd 2>/dev/null
/usr/sbin/sshd
/var/ossec/bin/wazuh-control start
tail -F /var/ossec/logs/ossec.log /var/log/auth.log
