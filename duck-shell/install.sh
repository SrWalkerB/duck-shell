#!/usr/bin/env bash
# Põe o Duck Shell na pasta da pessoa, sem precisar de administrador. Pode rodar de novo a qualquer hora.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd); data=${XDG_DATA_HOME:-$HOME/.local/share}; conf=${XDG_CONFIG_HOME:-$HOME/.config}
mkdir -p "$data"/{applications,aurorae/themes,kglobalaccel,plasma/shells,xdg-desktop-portal/portals,dbus-1/services} "$conf"/{systemd/user,xdg-desktop-portal,gtk-3.0,gtk-4.0,duck-shell}
[[ $src == "$data/duck-shell" ]] || ln -sfn "$src" "$data/duck-shell"
cp "$src/duck-shell.desktop" "$src/duck-settings.desktop" "$src/duck-welcome.desktop" "$data/applications/"
printf '[Desktop Entry]\nType=Application\nName=Duck Shell: compartilhar tela\nExec=%s\nNoDisplay=true\nX-KDE-Wayland-Interfaces=zkde_screencast_unstable_v1\n' "$(realpath "$src/lib/duck-cast")" > "$data/applications/duck-cast.desktop"
cp "$src/system/keys.desktop" "$data/kglobalaccel/duck-shell-keys.desktop"
cp "$src"/system/duck-session.target "$src"/system/duck-shell.service "$conf/systemd/user/"
cp "$src/system/run.sh" "$data/duck-run.sh.new"; mv "$data/duck-run.sh.new" "$data/duck-run.sh"
cp "$src/system/portals.conf" "$conf/xdg-desktop-portal/duck-portals.conf"
cp "$src/system/duck.portal" "$data/xdg-desktop-portal/portals/"; cp "$src/system/portal.service" "$data/dbus-1/services/org.freedesktop.impl.portal.desktop.duck.service"
rm -rf "$data/plasma/shells/duck.shell"; cp -r "$src/system/lock" "$data/plasma/shells/duck.shell"; sh "$src/wall.sh" "$(sed -n 's/.*"wallpaper": "\(.*\)".*/\1/p' "$conf/duck-shell/settings.json" 2>/dev/null)"
rm -rf "$data"/aurorae/themes/Duck{,Dark,Dots,DotsDark}; cp -r "$src"/system/frame/Duck{,Dark,Dots,DotsDark} "$data/aurorae/themes/"
# Nos apps GTK só acrescenta uma linha, para não apagar o que a pessoa já tinha.
for v in 3 4; do f="$conf/gtk-$v.0/gtk.css"; touch "$f"; cp "$src"/system/frame/*.svg "$conf/gtk-$v.0/"; grep -q duck.css "$f" || { echo "@import 'duck.css';" | cat - "$f" > "$f.new" && mv "$f.new" "$f"; }; done
if [[ ! -f $conf/duck-shell/first-run ]]; then
  # A dock começa com os favoritos do GNOME, se houver.
  l=$(gsettings get org.gnome.shell favorite-apps 2>/dev/null | grep -oE "[^' ]+\.desktop" | sed 's/\.desktop$//; s/.*/"&"/' | paste -sd,) || l=
  [[ -z $l || -e $conf/duck-shell/settings.json ]] || printf '{ "pinned": [%s,"duck-settings"] }\n' "$l" > "$conf/duck-shell/settings.json"
  kwriteconfig6 --file kwinrc --group Desktops --key Number 4; touch "$conf/duck-shell/first-run"; fi
# Animações das janelas: as nossas no lugar das três do KDE que fazem o mesmo. Ao trocar de área, o fundo fica parado.
rm -rf "$data/kwin/effects/duck-windows"; mkdir -p "$data/kwin/effects"; cp -r "$src/system/effect" "$data/kwin/effects/duck-windows"
# Empurrar a janela contra a barra maximiza, e a prévia de onde ela vai ficar é nossa.
rm -rf "$data/kwin/scripts/duck-push"; mkdir -p "$data/kwin/scripts" "$data/kwin/outline"; cp -r "$src/system/push" "$data/kwin/scripts/duck-push"; cp "$src/system/outline.qml" "$data/kwin/outline/duck.qml"
kwriteconfig6 --file kwinrc --group Plugins --key duck-pushEnabled true; kwriteconfig6 --file kwinrc --group Outline --key QmlPath kwin/outline/duck.qml
# As quatro últimas são telas do KDE que o shell não usa e ficavam 20 MB na memória o tempo todo.
for e in scale squash maximize overview windowview tileseditor outputlocator; do kwriteconfig6 --file kwinrc --group Plugins --key ${e}Enabled false; done
kwriteconfig6 --file kwinrc --group Plugins --key duck-windowsEnabled true; kwriteconfig6 --file kwinrc --group Effect-slide --key SlideBackground false
m=$(sed -n 's/.*"motion": \([0-9.]*\).*/\1/p' "$conf/duck-shell/settings.json" 2>/dev/null) || m=
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor "${m:-1}"
# O KWin não lê sozinho os teclados escolhidos na instalação do sistema.
if [[ -z $(kreadconfig6 --file kxkbrc --group Layout --key LayoutList) ]]; then
  l=$(localectl | sed -n 's/^ *X11 Layout: //p'); v=$(localectl | sed -n 's/^ *X11 Variant: //p')
  [[ -z $l || $l == *unset* ]] || { kwriteconfig6 --file kxkbrc --group Layout --key Use true; kwriteconfig6 --file kxkbrc --group Layout --key LayoutList "$l"; kwriteconfig6 --file kxkbrc --group Layout --key VariantList "$v"; }
fi
saved() { sed -n "s/.*\"$1\": \"\{0,1\}\([^\",]*\).*/\1/p" "$conf/duck-shell/settings.json" 2>/dev/null || true; }
sh "$src/look.sh" "$([[ $(saved dark) == true ]] && echo dark || echo light)" "$(saved accent)" "$(saved buttons)" "$(saved buttonSide)" "$(saved language)"
sh "$src/lock-rule.sh" "$(grep -q '"askPassword": false' "$conf/duck-shell/settings.json" 2>/dev/null && echo false || echo true)"
# Sobras de versões antigas, de quando peças do KDE faziam parte.
rm -rf "$data/duck-shell-modules" "$conf/xdg-desktop-portal/kde-portals.conf" "$conf/systemd/user/plasma-xdg-desktop-portal-kde.service.d"
systemctl --user daemon-reload; timeout 10 kbuildsycoca6 >/dev/null 2>&1 || true
