#!/bin/sh
# Tests wifi-join.sh with a pretend nmcli. Touches no real network.
t=$(mktemp -d) || exit 1
cat > "$t/nmcli" <<'FAKE'
#!/bin/sh
d=${0%/*}    # profiles: uuid|type|name|key-mgmt|autoconnect ; "air" holds the protection in range, "answer" what the password does
new=00000000-0000-0000-0000-000000000001
for last; do :; done
get() { awk -F'|' -v u="$last" -v n="$1" '$1==u{print $n}' "$d/profiles"; }
case "$*" in
    "-t -f UUID,TYPE connection show") awk -F'|' '{print $1":"$2}' "$d/profiles" ;;
    *"-g connection.id"*) get 3 ;;
    *"-g 802-11-wireless-security.key-mgmt"*) get 4 ;;
    "connection delete uuid "*) grep -v "^$4|" "$d/profiles" > "$d/p"; mv "$d/p" "$d/profiles" ;;
    "connection add type wifi ifname * con-name "*" autoconnect no ssid "*)
        key=; [ "${13}" = wifi-sec.key-mgmt ] && key=${14}
        echo "$new|802-11-wireless|$7|$key|no" >> "$d/profiles"
        echo "Connection '$7' ($new) successfully added." ;;
    "connection modify uuid $new connection.autoconnect yes") sed -i "/^$new/s/no\$/yes/" "$d/profiles" ;;
    *"connection up uuid "*)    # like NetworkManager: only a network with the saved protection will do
        case " $(cat "$d/air") " in *" $(get 4 | sed 's/^$/open/') "*) ;; *) echo "Error: The Wi-Fi network could not be found"; exit 10 ;; esac
        case $* in *--ask*) [ -z "$(get 4)" ] || [ "$(cat)" = secret ] || exit 98 ;; esac
        [ "$(cat "$d/answer")" = ok ] && exit 0
        echo "Error: Connection activation failed: Secrets were required, but not provided"; exit 4 ;;
    *) echo "unexpected: $*" >> "$d/unexpected"; exit 99 ;;
esac
FAKE
chmod +x "$t/nmcli"; : > "$t/unexpected"
fail=0
reset() { printf 'w1|802-3-ethernet|Cafe||yes\nv1|wireguard|Home||yes\nh1|802-11-wireless|Home|wpa-psk|yes\no1|802-11-wireless|Old||yes\n' > "$t/profiles"; echo "$1" > "$t/air"; echo "$2" > "$t/answer"; }
run() { echo secret | PATH="$t:$PATH" sh "$(dirname "$0")/wifi-join.sh" "$@"; got=$?; }
have() { sed -n 's/^00000000-.*|\(.*|.*\)$/new=\1/p; t; s/|.*//p' "$t/profiles" | tr '\n' ' '; }
is() { [ "$got $(have)" = "$1 $2 " ] || { echo "FAIL: $3: exit $got, profiles $(have)"; fail=1; }; }

reset wpa-psk ok;        run new Cafe wpa-psk;     is 0 "w1 v1 h1 o1 new=wpa-psk|yes" "protected network is kept"
reset wpa-psk refused;   run new Cafe wpa-psk;     is 1 "w1 v1 h1 o1" "refused password leaves nothing"
reset sae ok;            run new Cafe sae;         is 0 "w1 v1 h1 o1 new=sae|yes" "WPA3 network"
reset open ok;           run new Cafe wpa-psk;     is 1 "w1 v1 h1 o1" "open twin is never joined"
reset owe ok;            run new Cafe wpa-psk;     is 1 "w1 v1 h1 o1" "passwordless encrypted twin is never joined"
reset open ok;           run new Cafe open;        is 0 "w1 v1 h1 o1 new=|no" "real open network is kept, joined only by hand"
reset owe ok;            run new Cafe owe;         is 0 "w1 v1 h1 o1 new=owe|no" "encrypted network without password, joined only by hand"
reset wpa-psk ok;        run replace Home wpa-psk; is 0 "w1 v1 o1 new=wpa-psk|yes" "new password replaces the Wi-Fi entry only"
reset wpa-psk refused;   run replace Home wpa-psk; is 1 "w1 v1 h1 o1" "failed replacement keeps the old entry"
reset wpa-psk ok;        run up Home wpa-psk;      is 0 "w1 v1 h1 o1" "saved network"
reset wpa-psk refused;   run up Home wpa-psk;      is 10 "w1 v1 h1 o1" "saved network is never deleted"
reset "open wpa-psk" ok; run up Old wpa-psk;       is 10 "w1 v1 h1 o1" "saved open entry does not join a protected name"
reset "open wpa-psk" ok; run replace Old wpa-psk;  is 0 "w1 v1 h1 new=wpa-psk|yes" "the password then replaces that entry"
reset none ok;           echo "p1|802-11-wireless|Attic|none|yes" >> "$t/profiles"; run up Attic other; is 0 "w1 v1 h1 o1 p1" "saved WEP network"
reset open ok;           run up Old open;          is 0 "w1 v1 h1 o1" "saved open network"

[ -s "$t/unexpected" ] && { cat "$t/unexpected"; fail=1; }
rm -r "$t"
[ $fail = 0 ] && echo OK
exit $fail
