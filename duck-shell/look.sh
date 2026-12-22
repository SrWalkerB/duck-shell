#!/bin/sh
# Tema claro ou escuro e botões das janelas, nos apps e na moldura. Uso: look.sh light|dark [cor de destaque] [icons|dots] [right|left] [pt|en|es ou pt_BR]
dark=$([ "$1" = dark ] && echo Dark)
dots=$([ "$3" = dots ] && echo Dots); here=$(dirname "$(realpath "$0")"); conf=${XDG_CONFIG_HOME:-$HOME/.config}
# Os três espaços (_) do lado oposto têm a largura dos botões: assim o título fica no meio da janela.
if [ "$4" = left ]; then gtk=close,minimize,maximize: left=XIA right=___; else gtk=:minimize,maximize,close left=___ right=IAX; fi
# Os apps GTK leem este arquivo ao abrir.
for v in 3 4; do [ -d "$conf/gtk-$v.0" ] && cp "$here/system/frame/gtk$v${dots:+-dots}.css" "$conf/gtk-$v.0/duck.css"; done
icons=Papirus; [ "$dark" ] && [ -d /usr/share/icons/Papirus-Dark ] && icons=Papirus-Dark
gsettings set org.gnome.desktop.interface color-scheme "$([ "$dark" ] && echo prefer-dark || echo prefer-light)"
gsettings set org.gnome.desktop.interface icon-theme $icons
gsettings set org.gnome.desktop.interface font-name 'Inter 11'
gsettings set org.gnome.desktop.wm.preferences button-layout "$gtk"
gsettings set org.gnome.desktop.interface cursor-theme Adwaita
kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Adwaita
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae.v2
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "__aurorae__svg__Duck$dots$dark"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ShowToolTips false
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize None
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft "$left"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "$right"
# Alt + Tab: o desenho é nosso, com as cores escolhidas. O nome muda com a cor porque o KWin guarda o desenho na memória.
accent=${2:-#a3213f}; lang=${5:-${LANGUAGE:-${LANG:-pt}}}; lang=${lang%%[_.:]*}; case $lang in C|POSIX) lang=pt ;; esac
words=$here/lang/$lang.sed; [ -e "$words" ] || words=$here/lang/en.sed; [ "$lang" != pt ] || words=/dev/null
box=duck-$1-${accent#?}-$lang; dir=${XDG_DATA_HOME:-$HOME/.local/share}/kwin/tabbox; src=$here/system/switcher
rm -rf "$dir"/duck-*; mkdir -p "$dir/$box/contents/ui"; cp "$src/metadata.json" "$dir/$box/"
sed -f "$words" -e "s/\"DARK\"/\"$1\"/; s/ACCENT/$accent/" "$src/contents/ui/main.qml" > "$dir/$box/contents/ui/main.qml"
lock=contents/lockscreen/LockScreen.qml; to=${XDG_DATA_HOME:-$HOME/.local/share}/plasma/shells/duck.shell/$lock
[ ! -e "$to" ] || sed -f "$words" "$here/system/lock/$lock" > "$to"
kwriteconfig6 --file kwinrc --group TabBox --key LayoutName "$box"
kwriteconfig6 --file kwinrc --group TabBox --key HighlightWindows false
kwriteconfig6 --file kwinrc --group TabBoxAlternative --key HighlightWindows false
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true
