#!/bin/bash
# Prints 1 (plugged in) or 0 at the start and on every change; the bar listens (shell.qml).
# A failed read is skipped and tried again. "read -t" is a pause that starts no program.
file=${1:-$(ls /sys/class/power_supply/A*/online 2>/dev/null | head -1)}
[ -n "$file" ] || exit 0    # a desktop computer
exec {pause}<> <(:)
while :; do
    read -r now < "$file" && [ "$now" != "$last" ] && echo "$now" && last=$now
    read -t 0.2 -u $pause
done 2>/dev/null
