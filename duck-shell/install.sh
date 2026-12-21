#!/usr/bin/env bash
# Põe o Duck Shell na pasta da pessoa, sem precisar de administrador. Pode rodar de novo a qualquer hora.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd); data=${XDG_DATA_HOME:-$HOME/.local/share}; conf=${XDG_CONFIG_HOME:-$HOME/.config}
mkdir -p "$data"/{applications,aurorae/themes,kglobalaccel,plasma/shells,xdg-desktop-portal/portals,dbus-1/services} "$conf"/{systemd/user,xdg-desktop-portal,gtk-3.0,gtk-4.0,duck-shell}
[[ $src == "$data/duck-shell" ]] || ln -sfn "$src" "$data/duck-shell"
cp "$src/duck-shell.desktop" "$src/duck-settings.desktop" "$data/applications/"
printf '[Desktop Entry]\nType=Application\nName=Duck Shell: compartilhar tela\nExec=%s\nNoDisplay=true\nX-KDE-Wayland-Interfaces=zkde_screencast_unstable_v1\n' "$(realpath "$src/lib/duck-cast")" > "$data/applications/duck-cast.desktop"
cp "$src/system/keys.desktop" "$data/kglobalaccel/duck-shell-keys.desktop"
cp "$src"/system/duck-session.target "$src"/system/duck-shell.service "$conf/systemd/user/"
cp "$src/system/portals.conf" "$conf/xdg-desktop-portal/duck-portals.conf"
cp "$src/system/duck.portal" "$data/xdg-desktop-portal/portals/"; cp "$src/system/portal.service" "$data/dbus-1/services/org.freedesktop.impl.portal.desktop.duck.service"
rm -rf "$data/plasma/shells/duck.shell"; cp -r "$src/system/lock" "$data/plasma/shells/duck.shell"; sh "$src/wall.sh" "$(sed -n 's/.*"wallpaper": "\(.*\)".*/\1/p' "$conf/duck-shell/settings.json" 2>/dev/null)"
rm -rf "$data"/aurorae/themes/Duck{,Dark}; cp -r "$src"/system/frame/Duck{,Dark} "$data/aurorae/themes/"
# Nos apps GTK só acrescenta uma linha, para não apagar o que a pessoa já tinha.
for v in 3 4; do f="$conf/gtk-$v.0/gtk.css"; touch "$f"; cp -r "$src/system/frame/gtk$v.css" "$conf/gtk-$v.0/duck.css"; cp "$src"/system/frame/*.svg "$conf/gtk-$v.0/"; grep -q duck.css "$f" || { echo "@import 'duck.css';" | cat - "$f" > "$f.new" && mv "$f.new" "$f"; }; done
if [[ ! -f $conf/duck-shell/first-run ]]; then
  # A dock começa com os favoritos do GNOME, se houver.
  l=$(gsettings get org.gnome.shell favorite-apps 2>/dev/null | grep -oE "[^' ]+\.desktop" | sed 's/\.desktop$//; s/.*/"&"/' | paste -sd,) || l=
  [[ -z $l || -e $conf/duck-shell/settings.json ]] || printf '{ "pinned": [%s,"duck-settings"] }\n' "$l" > "$conf/duck-shell/settings.json"
  kwriteconfig6 --file kwinrc --group Desktops --key Number 4; touch "$conf/duck-shell/first-run"; fi
# Animações das janelas: as nossas no lugar das três do KDE que fazem o mesmo. Ao trocar de área, o fundo fica parado.
rm -rf "$data/kwin/effects/duck-windows"; mkdir -p "$data/kwin/effects"; cp -r "$src/system/effect" "$data/kwin/effects/duck-windows"
for e in scale squash maximize; do kwriteconfig6 --file kwinrc --group Plugins --key ${e}Enabled false; done
kwriteconfig6 --file kwinrc --group Plugins --key duck-windowsEnabled true; kwriteconfig6 --file kwinrc --group Effect-slide --key SlideBackground false
m=$(sed -n 's/.*"motion": \([0-9.]*\).*/\1/p' "$conf/duck-shell/settings.json" 2>/dev/null) || m=
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor "${m:-1}"
# O KWin não lê sozinho os teclados escolhidos na instalação do sistema.
if [[ -z $(kreadconfig6 --file kxkbrc --group Layout --key LayoutList) ]]; then
  l=$(localectl | sed -n 's/^ *X11 Layout: //p'); v=$(localectl | sed -n 's/^ *X11 Variant: //p')
  [[ -z $l || $l == *unset* ]] || { kwriteconfig6 --file kxkbrc --group Layout --key Use true; kwriteconfig6 --file kxkbrc --group Layout --key LayoutList "$l"; kwriteconfig6 --file kxkbrc --group Layout --key VariantList "$v"; }
fi
sh "$src/look.sh" "$(grep -q '"dark": true' "$conf/duck-shell/settings.json" 2>/dev/null && echo dark || echo light)" "$(sed -n 's/.*"accent": "\(#[0-9a-fA-F]*\)".*/\1/p' "$conf/duck-shell/settings.json" 2>/dev/null)"
if [[ -e /etc/pam.d/kde || -e /usr/lib/pam.d/kde ]]; then kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock --delete; kwriteconfig6 --file kscreenlockerrc --group Daemon --key LockOnResume --delete
else kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock false; kwriteconfig6 --file kscreenlockerrc --group Daemon --key LockOnResume false; echo "Bloqueio desligado: falta rodar install-system.sh" >&2; fi # senão nenhuma senha destravaria
# Sobras de versões antigas, de quando peças do KDE faziam parte.
rm -rf "$data/duck-shell-modules" "$conf/xdg-desktop-portal/kde-portals.conf" "$conf/systemd/user/plasma-xdg-desktop-portal-kde.service.d"
systemctl --user daemon-reload; timeout 10 kbuildsycoca6 >/dev/null 2>&1 || true
