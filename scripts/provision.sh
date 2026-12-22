#!/usr/bin/env bash
# Roda DENTRO da VM: scripts/vm.sh ssh 'bash -s' < scripts/provision.sh
set -euo pipefail
sudo pacman -Syu --noconfirm --needed \
  labwc hyprland kwin quickshell qt6-wayland qt6-svg qt6-5compat \
  mesa vulkan-virtio xorg-xwayland seatd polkit \
  pipewire wireplumber pipewire-pulse networkmanager upower udisks2 \
  foot nautilus gnome-text-editor gnome-calculator \
  fastfetch htop grim libnotify qt6-imageformats wlr-randr wtype swaybg xdg-desktop-portal-gtk \
  adwaita-icon-theme papirus-icon-theme inter-font ttf-dejavu
sudo mkdir -p /mnt/project
grep -q ' /mnt/project ' /etc/fstab || \
  echo 'project /mnt/project 9p trans=virtio,version=9p2000.L,ro,nofail 0 0' | sudo tee -a /etc/fstab >/dev/null
sudo systemctl daemon-reload
sudo modprobe 9p 2>/dev/null && { mountpoint -q /mnt/project || sudo mount /mnt/project; } || echo "Kernel atualizado: reinicie a VM"
pacman -Q labwc hyprland kwin quickshell
# Autologin no tty1 com o compositor escolhido em ~/.compositor
sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
printf '[Service]\nExecStart=\nExecStart=-/usr/bin/agetty --autologin dev --noclear %%I $TERM\n' | \
  sudo tee /etc/systemd/system/getty@tty1.service.d/autologin.conf >/dev/null
echo '[[ $(tty) == /dev/tty1 ]] && exec bash /mnt/project/scripts/session.sh "$(cat ~/.compositor 2>/dev/null)"' > ~/.bash_profile
[[ -f ~/.compositor ]] || echo labwc > ~/.compositor
sudo systemctl daemon-reload
# Boot 40 s mais rápido e locale UTF-8
sudo systemctl disable --now systemd-time-wait-sync.service
echo 'LANG=C.UTF-8' | sudo tee /etc/locale.conf >/dev/null
# Botões minimizar/maximizar nos apps GTK
dbus-run-session gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'
# Sem menu do GRUB: qualquer tecla na janela do QEMU travava o boot nele
sudo sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=0/' /etc/default/grub
sudo grub-mkconfig -o /boot/grub/grub.cfg
