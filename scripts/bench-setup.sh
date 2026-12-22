#!/usr/bin/env bash
# Roda DENTRO de uma VM de comparação: instala o desktop completo da distro e deixa entrando sozinho. Uso: bench-setup.sh gnome|kde
set -euo pipefail
if [[ $1 == hyprland ]]; then # a imagem já vem com o Hyprland
  sudo pacman -S --noconfirm --needed waybar mako swaybg xdg-desktop-portal-hyprland firefox foot nautilus gnome-text-editor gnome-calculator
  echo bench > ~/.compositor; echo "PRONTO: hyprland"; exit
fi
if command -v pacman >/dev/null; then
  if [[ $1 == gnome ]]; then sudo pacman -Syu --noconfirm --needed gnome mesa pipewire-pulse networkmanager
  else sudo pacman -Syu --noconfirm --needed plasma konsole dolphin mesa pipewire-pulse networkmanager; fi
  # Um só cuidando da rede: com os dois ligados, às vezes a VM subia sem rede.
  sudo systemctl disable systemd-time-wait-sync.service systemd-networkd systemd-networkd.socket systemd-networkd-wait-online; sudo systemctl enable NetworkManager
  sudo rm -f /etc/systemd/network/10-cloud-init-eth0.network; echo "network: {config: disabled}" | sudo tee /etc/cloud/cloud.cfg.d/99-net.cfg >/dev/null
  sudo sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=0/' /etc/default/grub; sudo grub-mkconfig -o /boot/grub/grub.cfg
else sudo dnf install -y "@$1-desktop" "kernel-modules-$(uname -r)"; fi
if [[ $1 == gnome ]]; then
  sudo mkdir -p /etc/gdm; printf '[daemon]\nAutomaticLoginEnable=True\nAutomaticLogin=dev\n' | sudo tee /etc/gdm/custom.conf >/dev/null; dm=gdm
  # Sem as janelas de boas-vindas, que só aparecem na primeira vez.
  mkdir -p ~/.config; echo yes > ~/.config/gnome-initial-setup-done
  dbus-run-session gsettings set org.gnome.shell welcome-dialog-last-shown-version 999 || true; pkill -f gvfsd-fuse || true # ele fica vivo e prenderia a conexão
else
  s=$(basename "$(ls /usr/share/wayland-sessions/plasma*.desktop | head -1)" .desktop)
  if [[ -e /usr/lib/systemd/system/plasmalogin.service ]]; then dm=plasmalogin; else dm=sddm; fi
  sudo mkdir -p /etc/$dm.conf.d; printf "[Autologin]\nUser=dev\nSession=$s\n" | sudo tee /etc/$dm.conf.d/auto.conf >/dev/null
  mkdir -p ~/.config; printf '[General]\nLastSeenVersion=99.0\nShouldShow=false\n' > ~/.config/plasma-welcomerc
  sudo systemctl mask plasma-setup.service 2>/dev/null || true
fi
sudo systemctl enable --force $dm; sudo systemctl set-default graphical.target; echo "PRONTO: $1 com $dm"
