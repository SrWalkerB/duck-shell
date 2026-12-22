#!/usr/bin/env bash
# Só no Arch: cria uma rede sem fio de mentira na VM e conecta pelo painel. Uso: scripts/test-wifi.sh kwin PASTA [welcome]
# "welcome": o passo Internet das boas-vindas, que só aparece quando há rede para escolher.
cd "$(dirname "$0")/.."; vm=$1; o=$2; mkdir -p "$o"; export VM_NAME=$vm
ap() { scripts/vm.sh -n $vm ssh "sudo pkill hostapd; sudo modprobe mac80211_hwsim radios=2; sudo mkdir -p /etc/NetworkManager/conf.d; printf '[keyfile]\nunmanaged-devices=interface-name:wlan0;interface-name:en*;interface-name:eth*\n' | sudo tee /etc/NetworkManager/conf.d/teste.conf >/dev/null; printf 'interface=wlan0\ndriver=nl80211\nssid=Casa: teste\nhw_mode=g\nchannel=1\nwpa=2\nwpa_key_mgmt=WPA-PSK\nrsn_pairwise=CCMP\nwpa_passphrase=$1\n' > /tmp/ap.conf; sudo ip addr replace 10.77.0.1/24 dev wlan0; sudo hostapd -B /tmp/ap.conf >/dev/null; pgrep dnsmasq >/dev/null || sudo dnsmasq --interface=wlan0 --bind-interfaces --dhcp-range=10.77.0.10,10.77.0.50 --port=0; sudo systemctl start NetworkManager"; }
net() { scripts/duck.sh $vm ipc status | grep -o '"net":"Conectando\|"on":true\|"net":"[^"]*"' | tail -1; }
wait_net() { for _ in $(seq 25); do r=$(net); [[ $r == *Conectando* ]] || break; sleep .6; done; sleep .8; net; }
saved() { scripts/vm.sh -n $vm ssh 'nmcli -g NAME connection show | grep -c Casa'; }
check() { [[ $2 == "$3" ]] && echo "ok    $1" || { echo "FALHA $1: $2"; bad=1; }; }
type() { scripts/qmp.py click 1394 135 sleep .5 text $1 key ret sleep .8; }
clean() { scripts/vm.sh -n $vm ssh 'sudo systemctl stop NetworkManager; sudo pkill hostapd; sudo pkill dnsmasq; sudo modprobe -r mac80211_hwsim; sudo rm /etc/NetworkManager/conf.d/teste.conf'; }
if [[ $3 == welcome ]]; then
  ap segredo123; scripts/vm.sh -n $vm ssh 'sudo nmcli connection delete id "Casa: teste" >/dev/null 2>&1; rm -f ~/.config/duck-shell/settings*.json'; scripts/duck.sh $vm sh 'systemctl --user reset-failed duck-shell; systemctl --user restart duck-shell; sleep 5'
  scripts/qmp.py key ret sleep .9 key ret sleep .9 key ret sleep 2.5; scripts/duck.sh $vm shot "$o/welcome-net.png"
  scripts/qmp.py click 700 345 sleep .8 text segredo123 key ret sleep .8; check "conecta pelas boas-vindas" "$(wait_net)" '"on":true'; scripts/duck.sh $vm shot "$o/welcome-net2.png"
  clean; exit ${bad:-0}
fi
ap segredo123; scripts/vm.sh -n $vm ssh 'sudo nmcli connection delete id "Casa: teste" >/dev/null 2>&1'; scripts/duck.sh $vm run >/dev/null; scripts/duck.sh $vm ipc open quick net >/dev/null; sleep 2.5
type errada12; check "senha errada avisa" "$(wait_net)" '"net":"Sem conexão"'; check "e não fica guardada" "$(saved)" 0
type segredo123; check "senha certa conecta" "$(wait_net)" '"on":true'; scripts/duck.sh $vm shot "$o/wifi.png"
ap outra4567; sleep 1; scripts/vm.sh -n $vm ssh 'sudo nmcli device disconnect wlan1 >/dev/null 2>&1'; sleep 2
scripts/qmp.py click 1394 135 sleep .8; check "rede conhecida que trocou de senha avisa" "$(wait_net)" '"net":"Sem conexão"'
type outra4567; check "e aceita a senha nova" "$(wait_net)" '"on":true'
scripts/duck.sh $vm ipc close; clean
exit ${bad:-0}
