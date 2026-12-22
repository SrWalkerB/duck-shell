#!/usr/bin/env bash
# Roda DENTRO da VM arch, duas vezes, com um reinício no meio: scripts/vm.sh -n arch ssh 'bash -s' < scripts/provision-arch.sh
set -euo pipefail
# Exatamente a lista do README, para saber se ela basta num Arch limpo (menos o compilador: o módulo já vem pronto de duck-shell/lib).
sudo pacman -Syu --noconfirm --needed \
  kwin quickshell kpipewire kconfig qt6-wayland qt6-svg qt6-imageformats qt6-5compat xorg-xwayland \
  pipewire wireplumber pipewire-pulse networkmanager bluez upower udisks2 xdg-desktop-portal-gtk libnotify \
  papirus-icon-theme adwaita-cursors inter-font
# Só para testar na VM.
sudo pacman -S --noconfirm --needed firefox foot nautilus gnome-text-editor gnome-calculator htop fastfetch python-gobject
# Memória comprimida, como o Fedora já traz. O zswap do Arch faria o mesmo trabalho duas vezes.
sudo pacman -S --noconfirm --needed zram-generator
printf '[zram0]\nzram-size = min(ram, 8192)\ncompression-algorithm = zstd\n' | sudo tee /etc/systemd/zram-generator.conf >/dev/null
grep -q zswap.enabled=0 /etc/default/grub || sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="/&zswap.enabled=0 /' /etc/default/grub
sudo mkdir -p /mnt/project /etc/systemd/system/getty@tty1.service.d
grep -q ' /mnt/project ' /etc/fstab || echo 'project /mnt/project 9p trans=virtio,version=9p2000.L,ro,nofail 0 0' | sudo tee -a /etc/fstab >/dev/null
printf '[Service]\nExecStart=\nExecStart=-/usr/bin/agetty --autologin dev --noclear %%I $TERM\n' | sudo tee /etc/systemd/system/getty@tty1.service.d/autologin.conf >/dev/null
echo '[[ $(tty) == /dev/tty1 ]] && exec bash /mnt/project/scripts/session.sh "$(cat ~/.compositor 2>/dev/null)"' > ~/.bash_profile
echo duck > ~/.compositor
# Um só cuidando da rede: com os dois ligados, às vezes a VM subia sem rede.
sudo systemctl disable systemd-time-wait-sync.service systemd-networkd systemd-networkd.socket systemd-networkd-wait-online; sudo systemctl enable NetworkManager bluetooth
sudo rm -f /etc/systemd/network/10-cloud-init-eth0.network; echo "network: {config: disabled}" | sudo tee /etc/cloud/cloud.cfg.d/99-net.cfg >/dev/null
sudo sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=0/' /etc/default/grub; sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo timedatectl set-timezone America/Sao_Paulo
sudo localectl set-x11-keymap us,br pc105 alt-intl, || true # os teclados deste computador
sudo systemctl daemon-reload
if sudo modprobe 9p 2>/dev/null && { mountpoint -q /mnt/project || sudo mount /mnt/project; }; then bash /mnt/project/duck-shell/install-system.sh; echo "PRONTO"; else echo "REINICIE a VM e rode de novo"; fi
