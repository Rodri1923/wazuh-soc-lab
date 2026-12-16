#!/bin/bash
sed -i "s|<address>.*</address>|<address>${WAZUH_MANAGER:-wazuh.manager}</address>|" /var/ossec/etc/ossec.conf
rsyslogd 2>/dev/null
/usr/sbin/sshd
/var/ossec/bin/wazuh-control start
tail -F /var/ossec/logs/ossec.log /var/log/auth.log
