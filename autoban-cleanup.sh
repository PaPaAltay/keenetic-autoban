#!/bin/sh
BAN_LIST="/opt/etc/autoban.list"; BAN_DURATION=86400; [ -f "$BAN_LIST" ] || exit 0
TMP=$(mktemp); NOW=$(date +%s)
while IFS=':' read -r ip timestamp; do
    if [ -n "$ip" ] && [ -n "$timestamp" ] && [ $((NOW - timestamp)) -lt $BAN_DURATION ]; then
        echo "$ip:$timestamp" >> "$TMP"
    else
        ipset del autoban "$ip" 2>/dev/null
    fi
done < "$BAN_LIST"
mv "$TMP" "$BAN_LIST"
logger -t autoban "Daily cleanup completed"
