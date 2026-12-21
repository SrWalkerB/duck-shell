#!/usr/bin/env bash
# Uso: scripts/vm.sh [-n main|dms|kwin|fedora|ftest] [start|headless|stop|ssh [cmd]|use labwc|hyprland|kwin|dms|plasma|snapshot NOME|restore NOME|reset]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; NAME="${VM_NAME:-main}"
if [[ ${1:-} == -n ]]; then NAME="$2"; shift 2; fi
KEY="$ROOT/vm/key"; SEED="$ROOT/vm/seed.iso"
case "$NAME" in
  main) VM="$ROOT/vm";      PORT=2222; BASE="$VM/Arch-Linux-x86_64-cloudimg.qcow2" ;;
  dms)  VM="$ROOT/vm/dms";  PORT=2223; BASE="$ROOT/vm/golden.qcow2" ;;
  kwin) VM="$ROOT/vm/kwin"; PORT=2224; BASE="$ROOT/vm/golden.qcow2" ;;
  fedora) VM="$ROOT/vm/fedora"; PORT=2225; BASE="$VM/image/Fedora-Cloud-Base-Generic-45-1.4.x86_64.qcow2" ;;
  ftest)  VM="$ROOT/vm/ftest";  PORT=2226; BASE="$ROOT/vm/fedora/image/Fedora-Cloud-Base-Generic-45-1.4.x86_64.qcow2" ;; # Fedora para testes automáticos
  *) echo "VM desconhecida: $NAME" >&2; exit 1 ;;
esac
mkdir -p "$VM"; DISK="$VM/disk.qcow2"; PID="$VM/qemu.pid"
SSH=(ssh -q -i "$KEY" -p "$PORT" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=3 dev@127.0.0.1)

running() { [[ -f $PID ]] && kill -0 "$(cat "$PID")" 2>/dev/null; }
need_off() { if running; then echo "Desligue a VM antes: scripts/vm.sh stop" >&2; exit 1; fi; }

start() {
  if running; then echo "VM já está ligada"; return; fi
  [[ -f $DISK ]] || qemu-img create -q -f qcow2 -F qcow2 -b "$BASE" "$DISK" 40G
  qemu-system-x86_64 -name "mini-shell-$NAME" -enable-kvm -cpu host -smp 8 -m "${VM_MEM:-4G}" \
    -drive file="$DISK",if=virtio,discard=unmap \
    -drive file="$SEED",media=cdrom,readonly=on \
    -device virtio-vga-gl,id=gpu0,xres=1600,yres=900 -display "$1" \
    -device virtio-keyboard-pci -device virtio-tablet-pci \
    -audiodev "$2",id=snd -device virtio-sound-pci,audiodev=snd \
    -nic user,model=virtio-net-pci,hostfwd=tcp:127.0.0.1:$PORT-:22 \
    -virtfs local,path="$ROOT",mount_tag=project,security_model=none,readonly=on \
    -qmp unix:"$VM/qmp.sock",server,nowait -serial file:"$VM/serial.log" \
    -pidfile "$PID" -daemonize
  local end=$((SECONDS + 60)); while ((SECONDS < end)); do "${SSH[@]}" true 2>/dev/null && { echo "VM pronta"; return; }; sleep 1; done
  echo "SSH não respondeu; veja $VM/serial.log" >&2; exit 1
}

case "${1:-start}" in
  start)    start gtk,gl=on,zoom-to-fit=on pipewire ;;
  headless) start egl-headless none ;;
  stop)     "${SSH[@]}" sudo poweroff || true; for _ in $(seq 75); do running || exit 0; sleep 1; done; echo "A VM não desligou" >&2; exit 1 ;;
  ssh)      shift; "${SSH[@]}" "$@" ;;
  use)      "${SSH[@]}" "echo '$2' > ~/.compositor && sudo systemctl restart getty@tty1" ;;
  snapshot) need_off; qemu-img snapshot -c "$2" "$DISK" ;;
  restore)  need_off; qemu-img snapshot -a "$2" "$DISK" ;;
  reset)    need_off; rm -f "$DISK"; echo "Disco apagado; o próximo start recria do zero" ;;
  *) sed -n 2p "$0"; exit 1 ;;
esac
