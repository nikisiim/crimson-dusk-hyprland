#!/bin/sh
# Join a Wi-Fi network for Wifi.qml. A password, if any, arrives on standard input.
#   wifi-join.sh up|new|replace NAME open|owe|wpa-psk|sae|other
# Exit: 0 joined, 10 a password is needed, anything else failed.
export LC_ALL=C.UTF-8
mode=$1 name=$2 kind=$3
# Wi-Fi profiles only: a network's name must never reach a wired or VPN profile.
same() {
    for u in $(nmcli -t -f UUID,TYPE connection show | sed -n 's/:802-11-wireless$//p'); do
        [ "$(nmcli -e no -g connection.id connection show uuid "$u")" = "$name" ] && echo "$u"
    done
}
remove() { nmcli connection delete uuid "$1" >/dev/null 2>&1; }

if [ "$mode" = up ]; then
    id=
    for u in $(same); do
        case $kind in open|owe) id=$u; break ;; esac
        # an entry saved without a password would join an open network posing as this one
        case $(nmcli -g 802-11-wireless-security.key-mgmt connection show uuid "$u") in wpa-*|sae|none) id=$u; break ;; esac    # none: WEP
    done
    [ -n "$id" ] || exit 10
    out=$(nmcli --wait 20 connection up uuid "$id" 2>&1)
    code=$?
    case $out in *"Secrets were required"*) code=10 ;; esac
    exit $code
fi

old=; [ "$mode" = replace ] && old=$(same)
# The protection is fixed before connecting, so a weaker network with the same name is never joined.
set -- type wifi ifname '*' con-name "$name" autoconnect no ssid "$name"
[ "$kind" = open ] || set -- "$@" wifi-sec.key-mgmt "$kind"
id=$(nmcli connection add "$@" 2>/dev/null | sed -n 's/.*(\([0-9a-f-]\{36\}\)).*/\1/p')
[ -n "$id" ] || exit 1
if nmcli --wait 20 --ask connection up uuid "$id" >/dev/null 2>&1; then
    # anyone can run a network without a password under the same name: that one is joined only by hand
    case $kind in open|owe) ;; *) nmcli connection modify uuid "$id" connection.autoconnect yes ;; esac
    for u in $old; do remove "$u"; done    # the old entry goes only once the new one works
else
    remove "$id"
    exit 1
fi
