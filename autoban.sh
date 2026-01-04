#!/bin/sh
LOGFILE="/opt/var/log/messages"; BAN_LIST="/opt/etc/autoban.list"; WHITELIST="/opt/etc/autoban.whitelist"
MAX_FAIL=3; POSFILE="/tmp/autoban.pos"; MAX_LOG_SIZE=5242880; BAN_DURATION=86400
ipset create autoban hash:ip 2>/dev/null
iptables -C INPUT -m set --match-set autoban src -j DROP 2>/dev/null || iptables -I INPUT -m set --match-set autoban src -j DROP
is_whitelisted() { IP="$1"; case "$IP" in 192.168.1.*) return 0 ;; esac; [ -f "$WHITELIST" ] || return 1; while IFS= read -r line; do entry=$(echo "$line" | sed 's/[[:space:]]*#.*$//; s/^[[:space:]]*//; s/[[:space:]]*$//'); [ -z "$entry" ] && continue; [ "$entry" = "$IP" ] && return 0; done < "$WHITELIST"; return 1; }
restore_bans() { [ -f "$BAN_LIST" ] || return; NOW=$(date +%s); while IFS=':' read -r ip timestamp; do if [ -n "$ip" ] && [ -n "$timestamp" ] && [ $((NOW - timestamp)) -lt $BAN_DURATION ]; then ipset add autoban "$ip" 2>/dev/null; fi; done < "$BAN_LIST"; }; restore_bans
[ -f "$LOGFILE" ] && [ $(wc -c < "$LOGFILE") -gt $MAX_LOG_SIZE ] && { logger -t autoban "Log rotated"; tail -n 1000 "$LOGFILE" > "$LOGFILE.tmp" && mv "$LOGFILE.tmp" "$LOGFILE"; }
LAST_LINE=$(cat "$POSFILE" 2>/dev/null || echo 0); CURRENT_LINES=$(wc -l < "$LOGFILE" 2>/dev/null || echo 0); echo "$CURRENT_LINES" > "$POSFILE"
[ "$CURRENT_LINES" -gt "$LAST_LINE" ] && { tail -n +$((LAST_LINE + 1)) "$LOGFILE" 2>/dev/null | grep -E 'ndm: auth: (failed login|invalid credentials)' | while IFS= read -r line; do IP=$(echo "$line" | grep -oE '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$'); if [ -n "$IP" ] && [ "$IP" != "127.0.0.1" ] && [ "$IP" != "0.0.0.0" ] && ! is_whitelisted "$IP"; then printf "%s\n" "$IP"; fi; done | sort | uniq -c | while read count ip; do if [ "$count" -ge "$MAX_FAIL" ] && ! ipset test autoban "$ip" 2>/dev/null; then echo "$ip:$(date +%s)" >> "$BAN_LIST"; ipset add autoban "$ip"; logger -t autoban "BAN $ip for 24h (attempts: $count)"; fi; done; }
