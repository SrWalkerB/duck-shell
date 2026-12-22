#!/usr/bin/env bash
# Compara a memória do Duck Shell com GNOME e KDE, uma VM por vez.
# Uso: scripts/bench.sh setup arch-gnome|arch-kde|fedora-gnome|fedora-kde|arch-hyprland   cria e instala
#      scripts/bench.sh apps VM            instala o Firefox e os apps do teste de uso pesado
#      scripts/bench.sh load VM            abre os mesmos apps e até 50 abas, medindo a cada passo
#      scripts/bench.sh run VM [VEZES]     liga, espera assentar, mede e desliga; kwin e ftest são o Duck Shell no Arch e no Fedora
set -euo pipefail
cd "$(dirname "$0")/.."; vm=$2; V=(scripts/vm.sh -n "$vm"); mkdir -p shots/bench
# Só liga com folga: a VM usa até 4 GB e o PC pode estar com outras coisas abertas.
room() { while [[ -e shots/bench/pause ]] || (($(awk '/MemAvailable/{print int($2 / 1048576)}' /proc/meminfo) < 7)); do sleep 10; done; }
case $1 in
  setup) room; "${V[@]}" headless; "${V[@]}" ssh "cloud-init status --wait >/dev/null; bash -s ${vm#*-}" < scripts/bench-setup.sh; "${V[@]}" stop
         "${V[@]}" headless; sleep 120; "${V[@]}" stop ;; # a primeira entrada cria índices e arquivos; não conta
  run)
    for i in $(seq "${3:-3}"); do
      room; "${V[@]}" headless >/dev/null; sleep "${SETTLE:-90}"
      echo "$vm $i $("${V[@]}" ssh "bash -s $([[ $i == 1 ]] && echo 12)" < scripts/bench-mem.sh)" | tee -a shots/bench/results.txt
      "${V[@]}" stop >/dev/null
    done ;;
  apps) room; "${V[@]}" headless >/dev/null; "${V[@]}" ssh 'p="firefox foot nautilus gnome-text-editor gnome-calculator"; if command -v pacman >/dev/null; then sudo pacman -S --noconfirm --needed $p; else sudo dnf install -y $p; fi' 2>&1 | tail -2; "${V[@]}" stop >/dev/null ;;
  load) room; "${V[@]}" headless >/dev/null; sleep "${SETTLE:-60}"; "${V[@]}" ssh 'bash -s' < scripts/bench-load.sh | sed "s/^/$vm /" | tee -a shots/bench/load.txt; "${V[@]}" stop >/dev/null ;;
esac
