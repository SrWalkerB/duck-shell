#!/bin/sh
# Põe o mesmo papel de parede na tela de bloqueio, que não enxerga as pastas da pessoa. Uso: wall.sh [IMAGEM]
img=$1; [ -r "$img" ] || img=$(dirname "$(realpath "$0")")/assets/wallpaper.jpg
to=${XDG_DATA_HOME:-$HOME/.local/share}/plasma/shells/duck.shell/contents/lockscreen
[ -d "$to" ] && cp "$img" "$to/wallpaper.new" && mv "$to/wallpaper.new" "$to/wallpaper.jpg" # o Qt reconhece o tipo pelo conteúdo
