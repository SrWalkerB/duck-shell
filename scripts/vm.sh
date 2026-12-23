#!/usr/bin/env bash
# Uso: scripts/vm.sh [-n main|dms|kwin|fedora|ftest|arch|atest] [start [keys]|headless [gpu]|stop|ssh [cmd]|use labwc|hyprland|kwin|dms|plasma|snapshot NOME|restore NOME|reset]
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
  arch)   VM="$ROOT/vm/arch";   PORT=2227; BASE="$ROOT/vm/Arch-Linux-x86_64-cloudimg.qcow2"; MEM=2G; CPUS=4 ;; # Arch limpo num PC fraco, para usar à mão
  atest)  VM="$ROOT/vm/atest";  PORT=2238; BASE="$ROOT/vm/Arch-Linux-x86_64-cloudimg.qcow2"; MEM=2G; CPUS=4 ;; # cópia da arch para testes: cp --reflink vm/arch/disk.qcow2 vm/atest/
  # Só para comparar a memória com outros desktops (scripts/bench.sh); podem ser apagadas à vontade.
  arch-gnome) VM="$ROOT/vm/bench/$NAME"; PORT=2231; BASE="$ROOT/vm/Arch-Linux-x86_64-cloudimg.qcow2" ;;
  arch-hyprland) VM="$ROOT/vm/bench/$NAME"; PORT=2235; BASE="$ROOT/vm/golden.qcow2" ;;
  dev) VM="$ROOT/vm/dev"; PORT=2236; BASE="$ROOT/vm/golden.qcow2"; VM_SRC="$VM/src" ;; # cópia da kwin com a própria pasta de código (git worktree), para desenvolver enquanto as outras são medidas
  arch-kde)   VM="$ROOT/vm/bench/$NAME"; PORT=2232; BASE="$ROOT/vm/Arch-Linux-x86_64-cloudimg.qcow2" ;;
  fedora-gnome) VM="$ROOT/vm/bench/$NAME"; PORT=2233; BASE="$ROOT/vm/fedora/image/Fedora-Cloud-Base-Generic-45-1.4.x86_64.qcow2" ;;
  fedora-kde)   VM="$ROOT/vm/bench/$NAME"; PORT=2234; BASE="$ROOT/vm/fedora/image/Fedora-Cloud-Base-Generic-45-1.4.x86_64.qcow2" ;;
  *) echo "VM desconhecida: $NAME" >&2; exit 1 ;;
esac
mkdir -p "$VM"; DISK="$VM/disk.qcow2"; PID="$VM/qemu.pid"
SSH=(ssh -q -i "$KEY" -p "$PORT" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=3 dev@127.0.0.1)

running() { [[ -f $PID ]] && kill -0 "$(cat "$PID")" 2>/dev/null; }
answers() { "${SSH[@]}" true 2>/dev/null; }
on() { if ! running; then echo "A VM $NAME está desligada. Ligue com: scripts/vm.sh -n $NAME start" >&2; exit 1; fi; }
need_off() { if running; then echo "Desligue a VM antes: scripts/vm.sh stop" >&2; exit 1; fi; }

start() {
  # Recém-desligada, ela ainda leva uns segundos para fechar; ligar nessa hora falharia.
  if running && ! answers; then echo "Esperando a VM $NAME terminar de fechar ou de ligar..."; for _ in $(seq 40); do running && ! answers || break; sleep 1; done; fi
  if running; then echo "A VM $NAME já está ligada"; return; fi
  echo "Ligando a VM $NAME, leva uns 10 segundos..."; ulimit -c 0 # o QEMU cai ao fechar, depois de o sistema já ter desligado; sem isto cada queda grava centenas de MB
  [[ -f $DISK ]] || qemu-img create -q -f qcow2 -F qcow2 -b "$BASE" "$DISK" 40G
  # Pelo Wayland, o GNOME do PC (Mutter 51.2) às vezes para de atualizar a janela quando ela muda de tamanho, e a VM parece travada. Pelo X11 não.
  # Sem vblank_mode=0, com a janela escondida atrás de outra, o QEMU espera 1 s por quadro e a VM inteira se arrasta.
  local x11=; [[ $1 != gtk* || $3 == keys || -z ${DISPLAY:-} ]] || x11=1
  ${x11:+env GDK_BACKEND=x11 vblank_mode=0} qemu-system-x86_64 -name "mini-shell-$NAME" -enable-kvm -cpu host -smp "${CPUS:-8}" -m "${VM_MEM:-${MEM:-4G}}" \
    -drive file="$DISK",if=virtio,discard=unmap \
    -drive file="$SEED",media=cdrom,readonly=on \
    -device virtio-vga-gl,id=gpu0,xres=1600,yres=900 -display "$1" \
    -device virtio-keyboard-pci -device virtio-tablet-pci \
    -audiodev "$2",id=snd -device virtio-sound-pci,audiodev=snd \
    -nic user,model=virtio-net-pci,hostfwd=tcp:127.0.0.1:$PORT-:22 \
    -virtfs local,path="${VM_SRC:-$ROOT}",mount_tag=project,security_model=none,readonly=on \
    -qmp unix:"$VM/qmp.sock",server,nowait -serial file:"$VM/serial.log" \
    -pidfile "$PID" -daemonize
  [[ -z $x11 ]] || "$ROOT/scripts/vm-window.py" "mini-shell-$NAME" 1600 927 || true # 900 da tela + 27 do menu
  [[ -z $x11 ]] || setsid -f "$ROOT/scripts/vm-window.py" "mini-shell-$NAME" "$VM/qmp.sock" </dev/null >/dev/null 2>&1 # solta na VM as teclas que o PC já soltou
  local end=$((SECONDS + 60)); while ((SECONDS < end)); do answers && { echo "VM pronta"; return; }; running || { echo "A VM fechou enquanto ligava; veja $VM/serial.log" >&2; exit 1; }; sleep 1; done
  echo "SSH não respondeu; veja $VM/serial.log" >&2; exit 1
}

case "${1:-start}" in
  start)    start gtk,gl=on,zoom-to-fit=on,grab-on-hover=on pipewire "${2:-}" ;; # start keys: com o mouse na janela, atalhos como Super + Espaço vão para a VM e não para o PC, mas a janela pode congelar
  headless) if [[ ${2:-} == gpu ]]; then export SDL_VIDEODRIVER=offscreen; start sdl,gl=on none ""; else start egl-headless none ""; fi ;; # headless gpu: sem copiar cada quadro para a memória, para medir fluidez
  # O pedido se perde se ela ainda está ligando, por isso repete.
  stop)     running || { echo "A VM $NAME já está desligada"; exit 0; }; echo "Desligando a VM $NAME..."; for i in $(seq 0 74); do running || { echo "VM desligada"; exit 0; }; ((i % 5)) || "${SSH[@]}" sudo poweroff || true; sleep 1; done; echo "A VM não desligou" >&2; exit 1 ;;
  ssh)      shift; on; "${SSH[@]}" "$@" ;;
  use)      on; "${SSH[@]}" "echo '$2' > ~/.compositor && sudo systemctl restart getty@tty1" ;;
  snapshot) need_off; qemu-img snapshot -c "$2" "$DISK" ;;
  restore)  need_off; qemu-img snapshot -a "$2" "$DISK" ;;
  reset)    need_off; rm -f "$DISK"; echo "Disco apagado; o próximo start recria do zero" ;;
  *) sed -n 2p "$0"; exit 1 ;;
esac
