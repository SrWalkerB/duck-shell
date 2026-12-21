#!/bin/sh
# Diz ao KWin se é para pedir a senha ao voltar da suspensão: lock-rule.sh true|false.
# Quem bloqueia quando a tela apaga é o shell, então o tempo próprio do KWin fica desligado.
# Sem o arquivo do PAM nenhuma senha destravaria: aí não se bloqueia nunca.
on=$1; [ -e /etc/pam.d/kde ] || [ -e /usr/lib/pam.d/kde ] || { on=false; echo "Bloqueio desligado: falta rodar install-system.sh" >&2; }
kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock false
kwriteconfig6 --file kscreenlockerrc --group Daemon --key LockOnResume "$on"
busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.kde.screensaver configure 2>/dev/null || true
