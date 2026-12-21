#!/usr/bin/env bash
# Roda na VM: mede a memória (PSS) do compositor e do shell e abre 3 apps
export XDG_RUNTIME_DIR=/run/user/1000 LANG=C.UTF-8
export WAYLAND_DISPLAY=$(cd $XDG_RUNTIME_DIR && ls -d wayland-? | head -1) QT_QPA_PLATFORM=wayland
pss() { for p in $(pgrep -x "$1"); do sudo awk '/^Pss:/{print $2}' /proc/$p/smaps_rollup; done | awk '{s+=$1} END{printf "%d", s/1024}'; }
for c in labwc Hyprland .Hyprland-wrapp kwin_wayland qs quickshell swaybg Xwayland; do v=$(pss $c); [ "$v" != 0 ] && echo "$c ${v}MB"; done
free -m | awk '/Mem/{print "RAM total em uso " $3 "MB"}'
for a in nautilus gnome-calculator foot; do setsid $a >/dev/null 2>&1 & sleep 1.5; done; sleep 2
