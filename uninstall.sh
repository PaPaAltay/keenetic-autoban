#!/bin/sh
/opt/etc/init.d/S99autoban stop 2>/dev/null
iptables -D INPUT -m set --match-set autoban src -j DROP 2>/dev/null
ipset destroy autoban 2>/dev/null
rm -f /opt/bin/autoban* /opt/bin/menu.sh /opt/etc/init.d/S99autoban
sed -i '/autoban-cleanup/d' /opt/etc/crontabs/root
/opt/etc/init.d/S10cron restart
echo "[✓] Удалено. Списки сохранены"
