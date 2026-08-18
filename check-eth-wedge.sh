#!/bin/bash
# NIC name — replace with yours (ip link)
IFACE=enp0s31f6
STATE=/run/eth-wedge-since
THRESHOLD_SEC=300
OUT=$(ethtool "$IFACE" 2>/dev/null)
LINK=$(echo "$OUT" | grep -oP 'Link detected:\s*\K\S+')
SPEED=$(echo "$OUT" | grep -oP '^\s*Speed:\s*\K\S+')
if [ "$LINK" = "yes" ] && [ -n "$SPEED" ] && [ "$SPEED" != "1000Mb/s" ]; then
    NOW=$(date +%s)
    [ -f "$STATE" ] || echo "$NOW" > "$STATE"
    SINCE=$(cat "$STATE")
    if [ $((NOW - SINCE)) -ge "$THRESHOLD_SEC" ]; then
        logger -t eth-wedge-watchdog "$IFACE wedged at ${SPEED:-unknown} for $((NOW - SINCE))s, rebooting"
        rm -f "$STATE"
        /sbin/reboot
    fi
else
    rm -f "$STATE"
fi
