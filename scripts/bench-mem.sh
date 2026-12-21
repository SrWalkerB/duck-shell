#!/usr/bin/env bash
# Roda DENTRO da VM, com o desktop aberto e parado: memória da sessão, do sistema todo e processador em 10 s. Sai uma linha: SESSÃO SISTEMA CPU%.
# Sessão: tudo que roda na conta da pessoa (Pss, que divide o que é compartilhado). Sistema: total menos disponível.
a=($(head -1 /proc/stat)); sleep 10; b=($(head -1 /proc/stat))
cpu=$(awk -v i=$((b[4] + b[5] - a[4] - a[5])) -v t=$((b[1]+b[2]+b[3]+b[4]+b[5]+b[6]+b[7] - a[1]-a[2]-a[3]-a[4]-a[5]-a[6]-a[7])) 'BEGIN{printf "%.1f", 100 * (1 - i / t)}')
all=$(for p in $(pgrep -u dev); do
  c=$(cat /proc/$p/comm 2>/dev/null); grep -qE 'session-[0-9]+\.scope' /proc/$p/cgroup 2>/dev/null && [[ $(cat /proc/$p/sessionid) == "$(cat /proc/self/sessionid)" ]] && continue # esta conexão
  sudo awk -v c="${c// /_}" '/^Pss:/{print int($2 / 1024 + .5), c}' /proc/$p/smaps_rollup 2>/dev/null; done | sort -rn)
echo "$(awk '{s += $1} END {print s}' <<< "$all") $(free -m | awk '/^Mem/{print $2 - $7}') $cpu"
[[ ${1:-} ]] && awk '{m[$2] += $1; n[$2]++} END {for (c in m) if (m[c]) print m[c], c, "x" n[c]}' <<< "$all" | sort -rn | head -"$1" || true
