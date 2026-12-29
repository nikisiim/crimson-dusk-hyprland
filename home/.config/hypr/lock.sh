#!/bin/sh
# Locks the screen. Used by hypridle, Super+L and the power panel, so locking never depends on hypridle running.
pgrep -x -u "$(id -u)" hyprlock >/dev/null && exit
log=$HOME/.cache/hyprlock.log
( : >> "$log" ) 2>/dev/null || log=/dev/null    # a log that cannot be written must not stop the lock
exec hyprlock >> "$log" 2>&1
