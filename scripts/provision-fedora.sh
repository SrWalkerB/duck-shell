#!/usr/bin/env bash
# Roda DENTRO da VM Fedora: scripts/vm.sh -n fedora ssh 'bash -s' < scripts/provision-fedora.sh
set -euo pipefail
# O que o Duck Shell precisa. Do KDE entram só o KWin, o que ele exige e a biblioteca de vídeo das miniaturas (kpipewire).
sudo dnf install -y --setopt=install_weak_deps=False \
  kwin quickshell kpipewire kf6-kconfig \
  qt6-qtwayland qt6-qtsvg qt6-qtimageformats kf6-kimageformats qt6-qt5compat mesa-dri-drivers mesa-vulkan-drivers mesa-libEGL mesa-libGL libglvnd-gles libglvnd-egl xorg-x11-server-Xwayland polkit \
  pipewire wireplumber pipewire-pulseaudio NetworkManager NetworkManager-wifi bluez upower udisks2 xdg-user-dirs \
  xdg-desktop-portal-gtk libnotify gnome-keyring papirus-icon-theme adwaita-icon-theme adwaita-cursor-theme rsms-inter-fonts dejavu-sans-fonts
# Só para testar na VM; o PC já tem os apps dele.
sudo dnf install -y --setopt=install_weak_deps=False \
  foot nautilus gnome-text-editor gnome-calculator htop fastfetch procps-ng desktop-file-utils python3-gobject gstreamer1 pipewire-gstreamer gstreamer1-plugins-good "kernel-modules-$(uname -r)"
sudo mkdir -p /mnt/project
grep -q ' /mnt/project ' /etc/fstab || \
  echo 'project /mnt/project 9p trans=virtio,version=9p2000.L,ro,nofail 0 0' | sudo tee -a /etc/fstab >/dev/null
sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
printf '[Service]\nExecStart=\nExecStart=-/usr/bin/agetty --autologin dev --noclear %%I $TERM\n' | \
  sudo tee /etc/systemd/system/getty@tty1.service.d/autologin.conf >/dev/null
echo '[[ $(tty) == /dev/tty1 ]] && exec bash /mnt/project/scripts/session.sh "$(cat ~/.compositor 2>/dev/null)"' > ~/.bash_profile
echo duck > ~/.compositor
sudo systemctl daemon-reload
sudo systemctl mask kmsconvt@tty1 # no Fedora 45 o kmscon toma o tty1 e impede o login automático
sudo systemctl enable getty@tty1
sudo modprobe 9p 2>/dev/null || sudo dnf install -y kernel-modules-extra
mountpoint -q /mnt/project || sudo mount /mnt/project || echo "Reinicie a VM para montar /mnt/project"
if [[ -f /mnt/project/duck-shell/install-system.sh ]]; then bash /mnt/project/duck-shell/install-system.sh; else echo "Rode este script de novo depois de reiniciar"; fi
rpm -q kwin quickshell; ! rpm -qa | grep -E '^plasma-(workspace|desktop|integration)|systemsettings|spectacle'
sudo timedatectl set-timezone America/Sao_Paulo
sudo localectl set-x11-keymap us,br pc105 alt-intl, # os teclados deste computador
