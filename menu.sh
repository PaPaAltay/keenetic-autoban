#!/bin/sh
BAN_LIST="/opt/etc/autoban.list"; WHITELIST="/opt/etc/autoban.whitelist"
[ -f "$BAN_LIST" ] || { echo "❌ Бан-лист не найден"; exit 1; }
show_bans() { [ -s "$BAN_LIST" ] && awk -F: '{print $1}' "$BAN_LIST" || echo "Нет активных банов"; }
show_whitelist() { grep -v '^[[:space:]]*#' "$WHITELIST" | grep '[^[:space:]]' || echo "Только 192.168.1.0/24 (авто)"; }
ban_ip() { printf "IP: "; read -r ip; if echo "$ip" | grep -Eq '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'; then echo "$ip:$(date +%s)" >> "$BAN_LIST"; ipset add autoban "$ip" 2>/dev/null; echo "✅ $ip забанен"; else echo "❌ Неверный IP"; fi; }
unban_ip() { printf "IP: "; read -r ip; if sed -i "/^$ip:/d" "$BAN_LIST" 2>/dev/null; then ipset del autoban "$ip" 2>/dev/null; echo "✅ $ip разбанен"; else echo "❌ IP не найден"; fi; }
add_whitelist() { printf "IP: "; read -r ip; if echo "$ip" | grep -Eq '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'; then if ! grep -q "^$ip\$" "$WHITELIST"; then echo "$ip" >> "$WHITELIST"; echo "✅ Добавлен в whitelist"; else echo "Уже есть"; fi; else echo "❌ Неверный IP"; fi; }
while true; do clear; echo "========================"; echo " 🔐 AUTOBAN — МЕНЮ"; echo "========================"; echo "1) Показать баны"; echo "2) Белый список"; echo "3) Забанить IP"; echo "4) Разбанить IP"; echo "5) Добавить в whitelist"; echo "0) Выход"; read -p "Выбор: " choice; case "$choice" in 1) show_bans; read -p "Enter...";; 2) show_whitelist; read -p "Enter...";; 3) ban_ip; read -p "Enter...";; 4) unban_ip; read -p "Enter...";; 5) add_whitelist; read -p "Enter...";; 0) break;; *) echo "Неверно"; sleep 1;; esac; done
