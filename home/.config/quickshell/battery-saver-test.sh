#!/bin/sh
# Tests battery-saver.sh together with hypridle's idle dimming (save, dim, restore). Touches nothing real.
# What hypridle dims to is read from its config, so changing it there without the script fails here.
idle_value=$(sed -n 's/.*on-timeout = brightnessctl -s set //p' "$(dirname "$0")/../hypr/hypridle.conf")
[ -n "$idle_value" ] || { echo "FAIL: no idle dim value found in hypridle.conf"; exit 1; }
t=$(mktemp -d) || exit 1
for c in powerprofilesctl notify-send; do printf '#!/bin/sh\n' > "$t/$c"; done
printf '#!/bin/sh\necho "s \\"balanced\\""\n' > "$t/busctl"
# A pretend screen with raw values up to 65535: "now" is the brightness, "saved" is what -s keeps and -r brings back.
cat > "$t/brightnessctl" <<'FAKE'
#!/bin/sh
d=${0%/*}; op=; max=65535
for a; do case $a in
    -q) ;;
    -s) cp "$d/now" "$d/saved" ;;
    -r) cp "$d/saved" "$d/now" ;;
    g) cat "$d/now" ;;
    -m) v=$(cat "$d/now"); echo "x,backlight,$v,$(( (v * 100 + max / 2) / max ))%,$max" ;;
    set) op=set ;;
    *%) [ "$op" = set ] && echo $(( (${a%\%} * max + 50) / 100 )) > "$d/now" ;;
    *) [ "$op" = set ] && echo "$a" > "$d/now" ;;
esac; done
FAKE
chmod +x "$t"/*
saver() { PATH="$t:$PATH" XDG_STATE_HOME="$t" sh "$(dirname "$0")/battery-saver.sh" "$1"; }
idle() { PATH="$t:$PATH" brightnessctl -s set "$idle_value"; }    # hypridle on-timeout
back() { PATH="$t:$PATH" brightnessctl -r; }                      # hypridle on-resume
start() { rm -f "$t/battery-saver"; echo "$1" > "$t/now"; echo "${2:-$1}" > "$t/saved"; }
fail=0
is() { [ "$(cat "$t/now")" = "$1" ] || { echo "FAIL: $2: screen is $(cat "$t/now"), expected $1"; fail=1; }; }
full=65535 sixty=39321 half=32768

start $full; saver low; is $sixty "25% while in use"; saver off; is $full "plugged in"
start $full; idle; saver low; back; is $sixty "25% while away, after coming back"; saver off; is $full "then plugged in"
start $full; saver low; idle; saver off; back; is $full "plugged in while away"
start 2000; saver low; saver off; is 2000 "very dim by hand stays dim"
start 105 $full; saver low; is 105 "lowest key steps, older value saved"; saver off; is 105 "then plugged in"
start 2; saver low; saver off; is 2 "the minimum the keys allow"
start 0; saver low; saver off; is $half "never restore a black screen"

rm -r "$t"
[ $fail = 0 ] && echo OK
exit $fail
