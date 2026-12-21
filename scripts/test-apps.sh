#!/usr/bin/env bash
# Apps que não são do shell e servem só para testar. Uso: scripts/test-apps.sh VM on|off   (VM Fedora)
cd "$(dirname "$0")/.."; apps="ptyxis foot nautilus gnome-text-editor gnome-calculator htop"
case $2 in on) c="sudo dnf install -y --setopt=install_weak_deps=False $apps; sync" ;; off) c="sudo dnf remove -y $apps" ;; *) sed -n 2p "$0"; exit 1 ;; esac
scripts/vm.sh -n "$1" ssh "$c 2>&1 | tail -1"
