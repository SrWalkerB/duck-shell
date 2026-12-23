#!/bin/sh
# O systemd sobe o shell por aqui (start) e avisa quando ele termina (stop). O próprio shell avisa que está bem (ok).
# Se a versão instalada não abrir, volta para a última que funcionou; se nem ela abrir, mostra um terminal com o que fazer.
data=${XDG_DATA_HOME:-$HOME/.local/share}; app=$data/duck-shell; good=$data/duck-shell.good
falls=$XDG_RUNTIME_DIR/duck-falls; back=$XDG_RUNTIME_DIR/duck-back # as quedas desta sessão e o que contar à pessoa na volta
same() { [ "$(realpath "$app")" = "$(realpath "$good")" ]; }
# Quem bloqueia a tela parada é o shell. Enquanto ele não volta, o KWin assume (on); com o shell firme de novo, larga (off).
guard() {
  set -- "$1" "${XDG_CONFIG_HOME:-$HOME/.config}/duck-shell/settings.json"; min=$(sed -n 's/.*"blankAfter": *\([0-9]*\).*/\1/p' "$2" 2>/dev/null); min=${min:-5}
  if [ "$1" = on ]; then
    [ "$min" -gt 0 ] && ! grep -q '"askPassword": *false' "$2" 2>/dev/null && { [ -e /etc/pam.d/kde ] || [ -e /usr/lib/pam.d/kde ]; } || return 0
    # Ao sair da sessão o KWin fecha antes do shell: não é queda, e esta regra não pode sobrar para outro desktop.
    timeout 3 busctl --user --auto-start=no call org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver GetActive >/dev/null 2>&1 || return 0
    kwriteconfig6 --file kscreenlockerrc --group Daemon --key Timeout $((min + 1)); on=true
  else on=false; fi
  kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock $on
  timeout 3 busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.kde.screensaver configure >/dev/null 2>&1
}
case $1 in
stop)
  [ "$SERVICE_RESULT" = success ] && exit 0
  date +%s >> "$falls"; [ -e "$back" ] || echo shell > "$back"
  guard on ;;
ok) # um minuto de pé: esquece as quedas e guarda esta versão
  rm -f "$falls" "$falls.help"; guard off; same && exit 0
  diff -rq "$app/" "$good/" >/dev/null 2>&1 && exit 0
  rm -rf "$good.new"; cp -rL "$app/." "$good.new" && rm -rf "$good" && mv "$good.new" "$good" ;;
start)
  now=$(date +%s); n=0; for t in $(cat "$falls" 2>/dev/null); do [ $((now - t)) -lt 90 ] && n=$((n + 1)); done
  if [ $n -ge 3 ] && [ -d "$good" ] && ! same; then
    [ -L "$app" ] || { rm -rf "$app.bad"; mv "$app" "$app.bad"; }
    ln -sfn "$good" "$app"; echo old > "$back"
  fi
  [ $n -lt 6 ] || [ -e "$falls.help" ] || { : > "$falls.help"; sh "$0" rescue; }
  [ $n -lt 6 ] || sleep 10
  exec /usr/bin/quickshell -p "$app" ;;
rescue)
  help='printf "O que o Duck Shell anotou:\n\n"; journalctl --user -u duck-shell -n 40 --no-pager -o cat | grep -E "ERROR|rror:|Failed|signal" | sort -u | tail -n 8; printf "\nO Duck Shell não conseguiu abrir. Seus arquivos estão bem e os apps abertos continuam aí.\nEle segue tentando sozinho. Para sair da sessão e entrar em outro desktop:\n\n  loginctl terminate-session %s\n\n" "$XDG_SESSION_ID"; exec "${SHELL:-sh}"'
  for t in 'ptyxis --' 'foot' 'kgx --' 'gnome-terminal --' 'konsole -e' 'alacritty -e' 'kitty' 'xterm -e'; do
    command -v "${t%% *}" >/dev/null || continue
    systemd-run --user --quiet --collect --slice=app.slice $t sh -c "$help"; break
  done ;;
esac
