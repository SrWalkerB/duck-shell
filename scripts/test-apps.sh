#!/usr/bin/env bash
# Apps que não são do shell e servem só para testar. Uso: scripts/test-apps.sh VM on|off   (VM Fedora)
set -euo pipefail
cd "$(dirname "$0")/.."; apps="ptyxis foot nautilus gnome-text-editor gnome-calculator htop"
case ${2:-} in on) say="Instalando"; c="sudo dnf install -y --setopt=install_weak_deps=False $apps && sync" ;; off) say="Tirando"; c="sudo dnf remove -y $apps && sync" ;; *) sed -n 2p "$0"; exit 1 ;; esac
scripts/vm.sh -n "$1" ssh true || { echo "A VM $1 não respondeu; ligue antes de rodar isto." >&2; exit 1; }
if [[ $2 == on ]] && scripts/vm.sh -n "$1" ssh "rpm -q $apps >/dev/null"; then echo "Os apps de teste já estão na VM: $apps"; exit 0; fi
echo "$say os apps de teste: $apps. Pode levar um minuto..."
if scripts/vm.sh -n "$1" ssh "$c" >/tmp/duck-test-apps.log 2>&1; then echo "Pronto"; else tail -5 /tmp/duck-test-apps.log >&2; echo "Não deu certo; o registro está em /tmp/duck-test-apps.log" >&2; exit 1; fi
