#!/usr/bin/env bash
# Bloqueia de verdade, erra a senha, acerta e confere. Uso: scripts/test-lock.sh VM PASTA
cd "$(dirname "$0")/.."; vm=$1; o=$2; mkdir -p "$o"; export VM_NAME=$vm
locked() { scripts/duck.sh $vm sh 'busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver GetActive'; }
shot() { timeout 12 scripts/duck.sh $vm shot "$o/lock-$vm-$1.png"; }
check() { [[ $2 == "$3" ]] && echo "ok    $1" || { echo "FALHA $1: $2"; bad=1; }; }
scripts/duck.sh $vm sh 'pkill -x foot; pkill gnome-calculato; rm -f /tmp/typed; sleep .3; setsid foot sh -c "cat > /tmp/typed" >/dev/null 2>&1 </dev/null & sleep 1.2'
scripts/vm.sh -n $vm ssh "faillock --user dev --reset 2>/dev/null; true" # o Arch trava a conta depois de 3 erros
n=$(($(scripts/duck.sh $vm sh 'cat /tmp/compositor.log | wc -l') + 1))
scripts/duck.sh $vm ipc open power "''" >/dev/null; sleep .8; scripts/qmp.py click 520 450 sleep 2.5; check "botão Bloquear bloqueia" "$(locked)" "b true"; shot 1
scripts/qmp.py text errada key ret sleep 3.5; check "senha errada não abre" "$(locked)" "b true"; shot 2
scripts/qmp.py text errada key ret sleep .6 text dev key ret sleep 4; check "senha certa logo depois de uma errada abre" "$(locked)" "b false"; shot 3
scripts/qmp.py text depois key ret sleep .4; check "nada digitado no bloqueio vaza para os apps" "$(scripts/duck.sh $vm sh 'cat /tmp/typed')" "depois"
err=$(scripts/duck.sh $vm sh "tail -n +$n /tmp/compositor.log | grep -iE 'lockscreen|built-in' | tail -5"); check "sem erro no visual" "$err" ""
exit ${bad:-0}
