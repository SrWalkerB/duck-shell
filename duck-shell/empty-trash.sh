#!/bin/sh
# Esvazia a lixeira. O gio cuida de todos os discos, mas esquece arquivos de nome repetido;
# o find apaga esses, e só os que já estavam lá quando a pessoa confirmou.
start=$(date +%s.%N)
gio trash --empty
cd "$HOME/.local/share/Trash" || exit
find files info -mindepth 1 -maxdepth 1 ! -newerct "@$start" -exec rm -rf -- {} +
