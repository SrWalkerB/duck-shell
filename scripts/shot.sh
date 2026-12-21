#!/usr/bin/env bash
# Roda na VM: manda um print PNG para o stdout.
export XDG_RUNTIME_DIR=/run/user/1000 LANG=C.UTF-8 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus QT_QPA_PLATFORM=wayland
export WAYLAND_DISPLAY=$(cd $XDG_RUNTIME_DIR && ls -d wayland-? | head -1)
if pgrep -x kwin_wayland >/dev/null; then python3 "$(dirname "$0")/shot.py"
else grim -; fi
