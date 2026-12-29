#!/bin/sh
# emoji.sh EMOJI : put an emoji into the active window.
# Apps built on Chrome (Claude, VS Code, Obsidian, WhatsApp…) lose part of a typed emoji, so
# there it is pasted instead, and what you had copied is put back afterwards.
pid=$(hyprctl activewindow -j | sed -n 's/^ *"pid": \([0-9]*\).*/\1/p')
[ -e "$(dirname "$(readlink "/proc/$pid/exe")")/chrome_100_percent.pak" ] ||
    grep -q libQt6WebEngineCore "/proc/$pid/maps" ||    # WhatsApp (ZapZap)
    exec wtype -- "$1"

exec 9> "$XDG_RUNTIME_DIR/emoji.lock"
flock 9    # quick clicks wait their turn, or one would save the other's emoji as "yours"
old=$(mktemp -p "$XDG_RUNTIME_DIR") || exit 1    # in memory, only you can read it
trap 'rm -f "$old"' EXIT
types=$(wl-paste -l 2>/dev/null)
type=$(echo "$types" | head -1)
for t in text/plain 'text/plain;charset=utf-8' image/png x-special/gnome-copied-files; do    # the last match wins
    echo "$types" | grep -qxF "$t" && type=$t
done
[ -z "$type" ] || wl-paste -n -t "$type" > "$old"
printf %s "$1" | wl-copy -t 'text/plain;charset=utf-8' 9>&-
wtype -M ctrl -k v -m ctrl
sleep 0.3    # the app reads the clipboard a moment later
if [ -n "$type" ]; then wl-copy -t "$type" < "$old" 9>&-; else wl-copy --clear; fi
