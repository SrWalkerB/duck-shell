#!/usr/bin/env bash
# Fotografa cada painel do Duck Shell. Uso: scripts/shots.sh VM PASTA
cd "$(dirname "$0")/.."; vm=$1; o=$2; mkdir -p "$o"
for p in "apps" "quick" "quick net" "quick snd" "cal" "back" "power"; do n=${p// /-}; scripts/duck.sh $vm ipc open $p $([[ $p == *" "* ]] || echo "''") >/dev/null; sleep .9; scripts/duck.sh $vm shot "$o/$n.png"; done; scripts/duck.sh $vm ipc close
