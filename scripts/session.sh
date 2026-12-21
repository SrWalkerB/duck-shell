#!/usr/bin/env bash
# Roda no login do tty1 da VM. Uso: session.sh [labwc|hyprland|kwin|duck|dms|plasma|bench]
P=/mnt/project
export XDG_SESSION_TYPE=wayland QT_QPA_PLATFORM=wayland MOZ_ENABLE_WAYLAND=1
case "${1:-labwc}" in
  labwc)    exec labwc -C $P/compositors/labwc >/tmp/compositor.log 2>&1 ;;
  hyprland) exec start-hyprland -- -c $P/compositors/hyprland/hyprland.lua >/tmp/compositor.log 2>&1 ;;
  bench)    exec start-hyprland -- -c $P/compositors/hyprland/bench.lua >/tmp/compositor.log 2>&1 ;;
  dms)      DESKTOP_SHELL=dms exec start-hyprland -- -c $P/compositors/hyprland/hyprland.lua >/tmp/compositor.log 2>&1 ;;
  plasma)   exec startplasma-wayland >/tmp/compositor.log 2>&1 ;;
  duck)     exec bash $P/duck-shell/start.sh >/tmp/compositor.log 2>&1 ;;
  kwin)     exec kwin_wayland --xwayland "qs -p $P/shell" >/tmp/compositor.log 2>&1 ;;
esac
