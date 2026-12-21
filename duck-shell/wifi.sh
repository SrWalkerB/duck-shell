#!/bin/sh
# Conecta numa rede com senha. A senha chega pela entrada, para não aparecer na lista de processos. Uso: wifi.sh REDE SEGURANÇA
export LC_ALL=C; IFS= read -r p
nmcli -g connection.id connection show id "$1" >/dev/null 2>&1 || new=1
case "$2" in *WPA1*|*WPA2*|"") key=wpa-psk ;; *WPA3*) key=sae ;; *) key=wpa-psk ;; esac
[ "$new" ] && { nmcli connection add type wifi con-name "$1" ssid "$1" connection.autoconnect no wifi-sec.key-mgmt $key >/dev/null || exit 1; }
printf 'set 802-11-wireless-security.psk %s\nsave\nquit\n' "$p" | nmcli connection edit id "$1" >/dev/null
if nmcli --wait 25 connection up id "$1"; then nmcli connection modify id "$1" connection.autoconnect yes
else code=$?; [ "$new" ] && nmcli connection delete id "$1" >/dev/null; exit $code; fi
