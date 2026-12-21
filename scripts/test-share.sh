#!/usr/bin/env bash
# Pede a tela como um navegador faria, escolhe com o mouse, confere a imagem e corta pela barra. Uso: scripts/test-share.sh VM PASTA
cd "$(dirname "$0")/.."; vm=$1; o=$2; mkdir -p "$o"; export VM_NAME=$vm
check() { [[ $2 == $3 ]] && echo "ok    $1: $2" || { echo "FALHA $1: $2 (esperado $3)"; bad=1; }; }
sharing() { scripts/duck.sh $vm ipc status | grep -o '"sharing":\[[^]]*\]'; }
ask() { scripts/duck.sh $vm sh "rm -f /tmp/cast.png; setsid python3 /mnt/project/scripts/portal-cast.py /tmp/cast.png $1 >/tmp/cast.log 2>&1 </dev/null & sleep 2.5"; }
frame() { scripts/vm.sh -n $vm ssh 'cat /tmp/cast.png' > "$o/cast-$vm-$1.png"; magick identify -format '%wx%h %[standard-deviation]' "$o/cast-$vm-$1.png" 2>/dev/null; }
scripts/duck.sh $vm sh 'pkill -x foot; pkill gnome-calculato; setsid gnome-calculator >/dev/null 2>&1 </dev/null & sleep 2.5'
ask; scripts/duck.sh $vm shot "$o/share-$vm.png"
scripts/qmp.py click 520 420 sleep .4 key ret sleep 2.5; check "a tela inteira chega ao app" "$(frame tela)" "1600x900 [1-9]*"
check "com o papel de parede junto" "$(magick "$o/cast-$vm-tela.png" -crop 1x1+30+450 -format '%[fx:u.a==1&&u.b<0.9]' info:)" "1"
check "a barra avisa" "$(sharing)" '"sharing":\["*'; scripts/duck.sh $vm shot "$o/sharing-$vm.png"
scripts/duck.sh $vm sh 'pkill -f portal-cast; sleep .8'; check "o aviso some quando o app sai" "$(sharing)" '"sharing":\[\]'
ask; scripts/qmp.py click 800 420 sleep .4 key ret sleep 2.5; s=$(frame janela); check "só a janela escolhida" "$s" "[1-9]*x[1-9]* [1-9]*"; [[ $s == 1600x900* ]] && { echo "FALHA veio a tela toda"; bad=1; }
scripts/duck.sh $vm shot "$o/bar-$vm.png" # o botão é o primeiro pedaço vermelho do lado direito
x=$(magick "$o/bar-$vm.png" -crop 500x1+1100+13 -fuzz 6% txt:- | awk -F'[,:]' '/#A3213F/ {print $1 + 1110; exit}'); scripts/qmp.py click ${x:-0} 23 sleep 1; check "Parar na barra corta" "$(sharing)" '"sharing":\[\]'
scripts/duck.sh $vm sh 'pkill -f portal-cast'; ask; scripts/qmp.py key esc sleep 1; check "Esc nega" "$(scripts/duck.sh $vm sh 'tail -1 /tmp/cast.log')" "Start recusado*"
scripts/duck.sh $vm sh 'pkill -f portal-cast; pkill gnome-calculato'
exit ${bad:-0}
