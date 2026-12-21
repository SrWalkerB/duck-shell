#!/usr/bin/env bash
# Uso: scripts/duck.sh VM [run|ipc FUNÇÃO [ARGS]|log|shot ARQUIVO|app NOME...|sh COMANDO]   (VM: kwin = Arch, fedora = Fedora)
set -euo pipefail
cd "$(dirname "$0")/.."; vm=$1; op=${2:-run}; shift 2 || true
ENV='export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus LANG=C.UTF-8 QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=Duck; export WAYLAND_DISPLAY=$(cd /run/user/1000 && ls -d wayland-? | head -1);'
S=(scripts/vm.sh -n "$vm" ssh)
case $op in
  run) "${S[@]}" "$ENV"' bash /mnt/project/duck-shell/install.sh; systemctl --user reset-failed duck-shell 2>/dev/null; systemctl --user restart duck-shell; sleep 3; journalctl --user -u duck-shell -b --since -8s -o cat | grep -vE "^(Started|Stopp|Stopped)" | cut -c1-260' ;;
  ipc) "${S[@]}" "$ENV timeout 5 quickshell -p /home/dev/.local/share/duck-shell ipc call duck $*" ;;
  log) "${S[@]}" 'journalctl --user -b -o cat _SYSTEMD_INVOCATION_ID=$(systemctl --user show -p InvocationID --value duck-shell)' ;;
  shot) "${S[@]}" 'timeout 15 bash /mnt/project/scripts/shot.sh' > "$1" ;;
  app) for a in "$@"; do "${S[@]}" "$ENV systemd-run --user --quiet --collect $a" </dev/null; done ;; # abre apps sem prender a conexão
  sh) "${S[@]}" "$ENV $*" ;;
esac
