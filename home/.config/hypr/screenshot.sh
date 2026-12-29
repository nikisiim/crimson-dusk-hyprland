#!/bin/sh
# Screenshot: saved in ~/Pictures/Screenshots and copied to the clipboard.
# "screenshot.sh area" lets you select a region; Esc cancels.
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%F_%H-%M-%S-%3N).png"

if [ "$1" = area ]; then
    # keep open popups open while selecting
    qs ipc call shot hold >/dev/null 2>&1
    # freeze the screen first: apps close their own menus when the selector takes over
    hyprpicker -r -z >/dev/null 2>&1 &
    freeze=$!
    trap 'kill $freeze 2>/dev/null; qs ipc call shot release >/dev/null 2>&1' EXIT
    sleep 0.2
    region=$(slurp) || exit 0
    grim -g "$region" "$file" || exit 1
else
    grim "$file" || exit 1
fi

wl-copy --type image/png < "$file"
notify-send -a Screenshot -i "$file" "Screenshot saved" "$file"
