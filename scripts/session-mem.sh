#!/usr/bin/env bash
# Roda na VM: PSS somado de todos os processos da sessão do usuário (fora ssh) + CPU parado em 10 s.
for p in $(pgrep -u dev); do
  c=$(cat /proc/$p/comm 2>/dev/null); case "$c" in sshd*|bash|ssh*|sudo|sleep|awk|session-mem*) continue ;; esac
  sudo awk -v c="$c" '/^Pss:/{print $2, c}' /proc/$p/smaps_rollup 2>/dev/null
done | sort -rn | awk '{s+=$1; if (NR<=5) t=t sprintf(" %s=%d", $2, $1/1024)} END{printf "sessão=%d MB |%s\n", s/1024, t}'
a=($(head -1 /proc/stat)); sleep 10; b=($(head -1 /proc/stat))
awk -v i=$((b[4]-a[4])) -v t=$(( (b[1]+b[2]+b[3]+b[4]+b[5]+b[6]+b[7]) - (a[1]+a[2]+a[3]+a[4]+a[5]+a[6]+a[7]) )) 'BEGIN{printf "CPU parado=%.1f%% (8 núcleos)\n", 100*(1-i/t)}'
