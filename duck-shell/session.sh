#!/bin/sh
# O KWin roda isto ao ficar pronto: conta ao sistema que há uma sessão gráfica e sobe o shell.
# Sem este passo o compartilhamento de tela não funciona.
export QT_QPA_PLATFORMTHEME=xdgdesktopportal # os apps leem tema e letra pelo portal
unset FONTCONFIG_FILE # essa letra é só do KWin
systemctl --user stop duck-session.target graphical-session.target xdg-desktop-portal.service 'xdg-desktop-portal-*' 2>/dev/null
systemctl --user reset-failed 2>/dev/null
rm -f "$XDG_RUNTIME_DIR"/duck-falls* "$XDG_RUNTIME_DIR/duck-back"
[ "${KWIN_RESTART_COUNT:-0}" -eq 0 ] || echo kwin > "$XDG_RUNTIME_DIR/duck-back" # o KWin caiu e o vigia dele o religou
systemctl --user unset-environment LANG LANGUAGE LC_ALL LC_MESSAGES # o idioma da entrada anterior pode ter ficado
systemctl --user import-environment LANG LANGUAGE WAYLAND_DISPLAY DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_ID QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME XCURSOR_THEME MOZ_ENABLE_WAYLAND
exec systemctl --user start duck-session.target
