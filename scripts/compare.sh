#!/usr/bin/env bash
# Mede e testa o dock em cada compositor (VM ligada): compare.sh [labwc hyprland kwin]
cd "$(dirname "$0")/.."; mkdir -p shots
for c in "${@:-labwc}"; do
  echo "== $c"; scripts/vm.sh use "$c"; sleep 6
  scripts/vm.sh ssh "bash /mnt/project/scripts/measure.sh $c" 2>&1 | grep -E 'MB|not|fail'
  # foot está em foco: clicar no ícone minimiza, clicar de novo restaura; depois abre a tela de apps
  python3 scripts/qmp.py sleep 1 shot shots/$c-a-windows.png click 735 856 sleep 1 shot shots/$c-b-minimized.png \
    click 735 856 sleep 1 shot shots/$c-c-restored.png click 928 856 sleep 1 shot shots/$c-d-apps.png
done
