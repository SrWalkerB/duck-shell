#!/bin/sh
# Tema claro ou escuro nos apps e na moldura das janelas. Uso: look.sh light|dark [cor de destaque]
dark=$([ "$1" = dark ] && echo Dark)
icons=Papirus; [ "$dark" ] && [ -d /usr/share/icons/Papirus-Dark ] && icons=Papirus-Dark
gsettings set org.gnome.desktop.interface color-scheme "$([ "$dark" ] && echo prefer-dark || echo prefer-light)"
gsettings set org.gnome.desktop.interface icon-theme $icons
gsettings set org.gnome.desktop.interface font-name 'Inter 11'
gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'
gsettings set org.gnome.desktop.interface cursor-theme Adwaita
kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Adwaita
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae.v2
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "__aurorae__svg__Duck$dark"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize None
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ''
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight IAX
# Alt + Tab: o desenho é nosso, com as cores escolhidas. O nome muda com a cor porque o KWin guarda o desenho na memória.
accent=${2:-#a3213f}; box=duck-$1-${accent#?}; dir=${XDG_DATA_HOME:-$HOME/.local/share}/kwin/tabbox; src=$(dirname "$(realpath "$0")")/system/switcher
rm -rf "$dir"/duck-*; mkdir -p "$dir/$box/contents/ui"; cp "$src/metadata.json" "$dir/$box/"
sed "s/\"DARK\"/\"$1\"/; s/ACCENT/$accent/" "$src/contents/ui/main.qml" > "$dir/$box/contents/ui/main.qml"
kwriteconfig6 --file kwinrc --group TabBox --key LayoutName "$box"
kwriteconfig6 --file kwinrc --group TabBox --key HighlightWindows false
kwriteconfig6 --file kwinrc --group TabBoxAlternative --key HighlightWindows false
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true
