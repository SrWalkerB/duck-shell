#!/bin/sh
# O KWin roda isto ao ficar pronto: conta ao sistema que há uma sessão gráfica e sobe o shell.
# Sem este passo o compartilhamento de tela não funciona.
export QT_QPA_PLATFORMTHEME=xdgdesktopportal # os apps leem tema e letra pelo portal
unset FONTCONFIG_FILE # essa letra é só do KWin
systemctl --user stop duck-session.target graphical-session.target xdg-desktop-portal.service 'xdg-desktop-portal-*' 2>/dev/null
systemctl --user reset-failed 2>/dev/null
systemctl --user import-environment WAYLAND_DISPLAY DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_ID QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME XCURSOR_THEME MOZ_ENABLE_WAYLAND
exec systemctl --user start duck-session.target
