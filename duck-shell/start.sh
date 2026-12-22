#!/usr/bin/env bash
# Entra no Duck Shell a partir de um terminal de texto (Ctrl + Alt + F3), sem outro desktop aberto nesse login.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
[[ -z ${WAYLAND_DISPLAY:-}${DISPLAY:-} ]] || { echo "Já há um desktop aberto aqui. Entre por um terminal de texto."; exit 1; }
[[ -e $src/lib/Duck/libduck.so ]] || { echo "Falta compilar: duck-shell/build.sh"; exit 1; }
export XDG_SESSION_TYPE=wayland QT_QPA_PLATFORM=wayland MOZ_ENABLE_WAYLAND=1 XDG_CURRENT_DESKTOP=Duck PLASMA_DEFAULT_SHELL=duck.shell XCURSOR_THEME=Adwaita
bash "$src/install.sh"
# O wrapper vem com o KWin: se ele cair, religa em segundos, na mesma sessão e com a tela ainda bloqueada, se estava.
# O malloc do KWin devolve logo ao sistema o que não usa mais.
exec env MALLOC_ARENA_MAX=2 MALLOC_TRIM_THRESHOLD_=131072 MALLOC_MMAP_THRESHOLD_=131072 FONTCONFIG_FILE="$src/system/fonts.conf" kwin_wayland_wrapper --xwayland "sh $src/session.sh"
