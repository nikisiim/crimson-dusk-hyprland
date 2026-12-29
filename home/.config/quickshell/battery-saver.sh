#!/bin/sh
# battery-saver.sh low|on|off : "low" (25%) only dims to 60%; "on" (10%) dims to 30% and turns on power-saving mode.
# "off" puts back the power mode and brightness you had before.
state="${XDG_STATE_HOME:-$HOME/.local/state}/battery-saver"    # must survive a restart
mkdir -p "$(dirname "$state")"
if [ "$1" = off ]; then
    [ -f "$state" ] || exit 0
    read -r profile level stage < "$state"
    [ "$level" -gt 0 ] || level=50%    # never restore a black screen
    brightnessctl -q set "$level"    # first: it is what you see
    brightnessctl -q -s    # so coming back from idle keeps it
    [ "$stage" = low ] || powerprofilesctl set "$profile"    # 25% never changed it
    rm "$state"
    exit 0
fi

screen() { brightnessctl -m | cut -d, -f4 | tr -d %; }
now=$(screen)
# raw value 10 is what hypridle.conf dims to when idle: undo that before reading
[ "$(brightnessctl g)" != 10 ] || { brightnessctl -q -r; now=$(screen); }
level=$(brightnessctl g)    # raw number: the lowest steps all round to 0%
if [ -f "$state" ]; then
    read -r profile level stage < "$state"
    # each step happens once, and 10% never goes back to the 25% step
    { [ "$stage" = "$1" ] || [ "$stage" = on ]; } && exit 0
fi
# busctl answers at once; powerprofilesctl takes 0.1 s before the screen can dim
profile=$(busctl get-property net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile | cut -d'"' -f2)
echo "$profile $level $1" > "$state"
percent=$(cat /sys/class/power_supply/BAT*/capacity | head -1)
if [ "$1" = on ]; then
    [ "$now" -gt 30 ] && brightnessctl -q set 30%
    powerprofilesctl set power-saver
    notify-send -u critical -a "Low battery" "Battery low: $percent%" "Power saver is on and the screen is dimmed. Plug in the charger."
else
    [ "$now" -gt 60 ] && brightnessctl -q set 60%
    notify-send -a "Low battery" "Battery at $percent%" "The screen is a bit dimmer to save power."
fi
brightnessctl -q -s    # so coming back from idle keeps it
