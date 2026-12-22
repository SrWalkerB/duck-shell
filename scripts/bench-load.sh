#!/usr/bin/env bash
# Roda DENTRO da VM, com o desktop recém-aberto: abre os mesmos apps e abas em qualquer desktop e mede depois de cada passo.
# Uma linha por passo: PASSO LIVRE_MB DESKTOP_MB APPS_MB SWAP_MB ESPERA% (tempo em que tudo parou esperando memória, nos últimos segundos) MORTOS PÁGINAS_ABERTAS
# As páginas saem da própria VM, em endereços diferentes, para o Firefox separar cada uma como faz com sites de verdade.
set -uo pipefail
export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
export WAYLAND_DISPLAY=$(cd $XDG_RUNTIME_DIR && ls -d wayland-? | head -1)
w=$(mktemp -d); cat > "$w/index.html" <<'H'
<!doctype html><title>Página de teste</title><body><script>
// Do tamanho de um site comum: 6 mil elementos, 12 imagens de 800x600 e 25 MB de dados.
let h = ""; for (let i = 0; i < 3000; i++) h += `<div style="padding:4px"><span>Linha ${i} de texto qualquer para ocupar espaço</span></div>`; document.body.innerHTML = h;
for (let i = 0; i < 12; i++) { const c = document.createElement("canvas"); c.width = 800; c.height = 600; const x = c.getContext("2d"); for (let j = 0; j < 400; j++) { x.fillStyle = `hsl(${j * 7 + i * 30} 60% 50%)`; x.fillRect(Math.random() * 800, Math.random() * 600, 60, 60); } document.body.append(c); }
window.keep = Array.from({ length: 330000 }, (_, i) => ({ i, t: "item " + i }));
</script>
H
(cd "$w" && exec python3 -m http.server 8099 --bind 0.0.0.0) >/dev/null 2>/tmp/bench-http.log & srv=$!
app() { local n=$1; shift; systemd-run --user --quiet --collect --slice=benchapps.slice --unit="bench-$n-$RANDOM" --setenv=WAYLAND_DISPLAY="$WAYLAND_DISPLAY" --setenv=MOZ_ENABLE_WAYLAND=1 --setenv=XDG_SESSION_TYPE=wayland "$@"; }
pss() { sudo sh -c 'for p in $(pgrep -u dev); do printf "%s %s %s\n" "$(cat /proc/$p/sessionid 2>/dev/null)" "$(cut -d: -f3 /proc/$p/cgroup 2>/dev/null)" "$(awk "/^Pss:/{print \$2}" /proc/$p/smaps_rollup 2>/dev/null)"; done' | awk -v me="$(cat /proc/self/sessionid)" 'NF == 3 {if ($2 ~ /benchapps/) a += $3; else if (!($1 == me && $2 ~ /session-/)) d += $3} END {printf "%d %d", d / 1024, a / 1024}'; }
stall() { awk -F'total=' '/^full/{print $2}' /proc/pressure/memory 2>/dev/null || echo 0; }
kills() { awk '/^oom_kill /{print $2}' /proc/vmstat; }
k0=$(kills)
step() { # nome, espera
  local s=$(stall) t=$(date +%s%N); sleep "$2"
  local e=$(awk -v a="$s" -v b="$(stall)" -v n=$(( ($(date +%s%N) - t) / 1000 )) 'BEGIN{printf "%.1f", 100 * (b - a) / n}')
  local p=$(pss); echo "$1 $(free -m | awk '/^Mem/{print $7}') $p $(free -m | awk '/^Swap/{print $3}') $e $(( $(kills) - k0 )) $(grep -c "GET / " /tmp/bench-http.log)"; }
step parado 3
app files nautilus --new-window; app text gnome-text-editor --standalone; app calc gnome-calculator; app term foot; step apps 12
prof=$(mktemp -d); printf 'user_pref("browser.shell.checkDefaultBrowser", false);\nuser_pref("browser.aboutwelcome.enabled", false);\nuser_pref("datareporting.policy.dataSubmissionEnabled", false);\nuser_pref("browser.tabs.unloadOnLowMemory", false);\nuser_pref("termsofuse.bypassNotification", true);\n' > "$prof/user.js"
n=0; tabs() { while ((n < $1)); do n=$((n + 1)); if ((n == 1)); then app web firefox --no-remote --profile "$prof" "http://127.0.0.$n:8099/"; sleep 6; else timeout 20 firefox --profile "$prof" --new-tab "http://127.0.0.$n:8099/" >/dev/null 2>&1; sleep .7; fi; done; }
for t in ${TABS:-10 20 30 40 50}; do tabs $t; step "abas$t" 8; done
systemctl --user stop benchapps.slice; kill $srv; rm -rf "$w" "$prof"
