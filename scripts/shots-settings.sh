#!/usr/bin/env bash
# Print de cada página das Configurações. Uso: scripts/shots-settings.sh VM PASTA
cd "$(dirname "$0")/.."; vm=$1; o=$2; mkdir -p "$o"
for p in net bt screen sound look dock notices keyboard system; do scripts/duck.sh $vm ipc open settings $p >/dev/null; sleep .7; scripts/duck.sh $vm shot "$o/$vm-$p.png"; done
magick montage $(for p in net bt screen sound look dock notices keyboard system; do echo "$o/$vm-$p.png"; done) -crop 1100x760+250+40 +repage -tile 3x3 -geometry 700x+6+6 "$o/$vm-all.png"
