#!/usr/bin/env bash
# Roda na VM, com o Hyprland aberto: compila o plugin de barra de título.
# Repita depois de cada atualização do Hyprland.
set -euo pipefail
export XDG_RUNTIME_DIR=/run/user/1000 LANG=C.UTF-8
export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t $XDG_RUNTIME_DIR/hypr | head -1)
sudo pacman -S --noconfirm --needed hyprpm base-devel cmake meson cpio git
hyprpm update --no-shallow || hyprpm update
hyprpm list | grep -q hyprland-plugins || { yes || true; } | hyprpm add https://github.com/hyprwm/hyprland-plugins
hyprpm enable hyprbars
hyprpm list
