#!/bin/sh
set -e
if ! [ -d /opt/bin ]; then echo "❌ Entware не установлен"; exit 1; fi
opkg update >/dev/null
opkg install -force-reinstall busybox-syslogd ipset iptables cron >/dev/null 2>&1
/opt/etc/init.d/S01syslogd start 2>/dev/null || true
/opt/etc/init.d/S10cron start 2>/dev/null || true
for f in autoban.sh autoban-cleanup.sh autoban-daemon.sh menu.sh; do install -m 755 "$f" /opt/bin/; done
mkdir -p /opt/etc
touch /opt/etc/autoban.list
if [ ! -f /opt/etc/autoban.whitelist ]; then
  echo "# 🛡️ Локальная сеть Keenetic (192.168.1.0/24) защищена автоматически" > /opt/etc/autoban.whitelist
  echo "# Добавьте сюда доверенные ПУБЛИЧНЫЕ IP:" >> /opt/etc/autoban.whitelist
fi
cat > /opt/etc/init.d/S99autoban <<'INIT'
#!/bin/sh
ENABLED=yes
PROCS=autoban-daemon.sh
PATH=/opt/bin:/opt/sbin:/usr/bin:/bin:/sbin
. /opt/etc/init.d/rc.func
INIT
chmod +x /opt/etc/init.d/S99autoban
ipset create autoban hash:ip 2>/dev/null || true
iptables -C INPUT -m set --match-set autoban src -j DROP 2>/dev/null || iptables -I INPUT -m set --match-set autoban src -j DROP
grep -q autoban-cleanup.sh /opt/etc/crontabs/root 2>/dev/null || echo "0 0 3 * * /opt/bin/autoban-cleanup.sh >/dev/null 2>&1" >> /opt/etc/crontabs/root
/opt/etc/init.d/S10cron restart
/opt/etc/init.d/S99autoban start
echo; echo "[✓] Установка завершена!"; echo "    Управление: /opt/bin/menu.sh"
