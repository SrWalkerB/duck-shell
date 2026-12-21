#!/usr/bin/env bash
# Pede uma mudança de administrador, erra a senha, acerta e cancela. Uso: scripts/test-auth.sh VM PASTA
cd "$(dirname "$0")/.."; vm=$1; o=$2; mkdir -p "$o"; export VM_NAME=$vm
check() { [[ $2 == "$3" ]] && echo "ok    $1" || { echo "FALHA $1: $2 (esperado $3)"; bad=1; }; }
asking() { scripts/duck.sh $vm ipc status | grep -o '"asking":[a-z]*'; }
# O pedido sai de dentro da sessão, como um app faria.
ask() { scripts/duck.sh $vm sh "rm -f /tmp/auth; systemd-run --user --quiet --collect sh -c 'pkexec id -u > /tmp/auth 2>&1; echo fim=\$? >> /tmp/auth'; sleep 1.5"; }
result() { scripts/duck.sh $vm sh 'cat /tmp/auth | tr "\n" " "'; }
ask; check "a janela aparece" "$(asking)" '"asking":true'; scripts/duck.sh $vm shot "$o/auth-$vm-1.png"
scripts/qmp.py text errada key ret sleep 3.5; check "senha errada continua pedindo" "$(asking)" '"asking":true'; scripts/duck.sh $vm shot "$o/auth-$vm-2.png"
scripts/qmp.py text dev key ret sleep 1.5; check "senha certa libera" "$(result)" "0 fim=0 "; check "e a janela some" "$(asking)" '"asking":false'
ask; scripts/qmp.py key esc sleep 1; check "Esc nega" "$(result | grep -o 'fim=.*')" "fim=126 "
exit ${bad:-0}
