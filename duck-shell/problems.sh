#!/bin/sh
# Quedas de programas e o registro do shell, para a página Problemas. Uso: problems.sh list [gone] | report [HORA PID]
# Quem guarda as quedas é o systemd-coredump, que já vem no Fedora e no Arch. Nada sai do computador.
pt() { [ "${DUCK_LANG:-pt}" = pt ] && echo "$1" || echo "$2"; } # o registro é técnico: fora do português, vai em inglês
case $1 in
list) l=$(coredumpctl list --json=short --no-pager --since=-30days -n 60 2>/dev/null); echo "${l:-[]}"
  [ -z "$2" ] || echo "$l" | grep -oE '"exe":"[^"]+"' | cut -d'"' -f4 | sort -u | while read -r f; do [ -e "$f" ] || echo "$f"; done ;; # com "gone", também os que já saíram do computador
report)
  . /etc/os-release
  echo "$(pt Sistema System): $PRETTY_NAME, kernel $(uname -r)"
  echo "KWin: $(QT_QPA_PLATFORM=offscreen kwin_wayland --version 2>/dev/null | cut -d' ' -f2)   Quickshell: $(quickshell --version 2>/dev/null | head -1)"
  echo "$(pt "Placa de vídeo" Graphics): $(cat /sys/class/drm/card*/device/uevent 2>/dev/null | sed -n 's/^DRIVER=//p' | sort -u | paste -sd' ')"
  if [ -n "$2" ]; then
    s=$(($2 / 1000000)); printf '\n== %s\n' "$(pt "A queda" "The crash")"
    coredumpctl info --no-pager --since=@$((s - 1)) --until=@$((s + 1)) "$3" 2>/dev/null | grep -vE '^ *(Hostname|Machine ID|Boot ID|Storage|Owner UID|Message|Invocation):|^ *Module .* from (rpm|deb) ' | head -60
    set -- --since=@$((s - 120)) --until=@$((s + 5))
  else set -- -b; fi
  printf '\n== %s\n' "$(pt "O que o Duck Shell anotou" "What Duck Shell logged")"; journalctl --user _SYSTEMD_USER_UNIT=duck-shell.service --no-pager -o short-iso --no-hostname "$@" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | tail -n 150 ;;
esac
