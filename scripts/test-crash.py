#!/usr/bin/env python3
"""Derruba cada peça de propósito e confere se volta. Uso: test-crash.py VM shell|freeze|settings|broken|kwin|lock"""
import re
from duck import *
def alive(): return duck("ipc", "probe").startswith("{")
def pid(p="quickshell"): return sh(f"pgrep -x {p}")
def fresh_pid(old, p="quickshell"): return until(lambda: pid(p) not in ("", old) and alive(), wait=15)
def said(): return until(lambda: any(w in n.lower() for n in status().get("notices", []) for w in ("volt", "back", "volvi", "volví")), wait=6)
def restart(): sh("systemctl --user reset-failed duck-shell; systemctl --user restart duck-shell"); time.sleep(.5); until(alive, wait=8)
part = sys.argv[2]; S = "~/.config/duck-shell/settings.json"; D = "~/.local/share"
sh("rm -f $XDG_RUNTIME_DIR/duck-falls* $XDG_RUNTIME_DIR/duck-back; pkill -x foot; gsettings get org.gnome.desktop.interface color-scheme >/dev/null"); until(alive, wait=8)

if part == "shell":
    duck("app", "foot"); time.sleep(1); a = pid(); sh("pkill -SEGV -x quickshell")
    eq("o shell caiu e voltou", fresh_pid(a), True); eq("o app continua aberto", [w["app"] for w in windows()], ["foot"]); eq("avisa que voltou", said(), True)
    duck("shot", f"shots/crash-back-{VM}.png"); duck("ipc", "open", "settings", "problems"); time.sleep(2.5); duck("shot", f"shots/crash-page-{VM}.png")
    eq("a queda está no registro", "quickshell" in sh(f"sh {D}/duck-shell/problems.sh list"), True)
    r = sh(f"set -- $(sh {D}/duck-shell/problems.sh list | python3 -c 'import json,sys; c=[c for c in json.load(sys.stdin) if c[\"exe\"].endswith(\"quickshell\")]; c=max(c,key=lambda c:c[\"time\"]); print(c[\"time\"],c[\"pid\"])'); sh {D}/duck-shell/problems.sh report $1 $2")
    eq("o relatório tem as versões, a queda e o registro, sem o nome do computador", [bool(re.search(x, r)) for x in (r"KWin: \d", r"Quickshell: \S", "SIGSEGV|11 \\(SEGV", "#0 ", "Launching config", "Hostname")], [True] * 5 + [False])
    a = pid(); sh("systemctl --user restart duck-shell"); fresh_pid(a); time.sleep(1); eq("reinício normal não conta como queda", sh("cat $XDG_RUNTIME_DIR/duck-back"), "")
if part == "freeze":
    a = pid(); sh("pkill -STOP -x quickshell"); t = time.time(); ok = until(lambda: pid() not in ("", a) and alive(), wait=48)
    eq("congelado, o systemd religou", ok, True); print(f"      em {time.time() - t:.0f} s"); eq("avisa que voltou", said(), True)
if part == "settings":
    keep = '{"accent":"#2c6e49","iconSize":60,"pinned":["foot"]}'
    sh(f"systemctl --user stop duck-shell; rm -f ~/.config/duck-shell/settings*; echo '{keep}' > {S}"); restart(); time.sleep(4.5)
    for name, junk in (("cortado no meio", '{ "accent": "#2c'), ("vazio", ""), ("com outra coisa", "[1,2]")):
        sh(f"systemctl --user stop duck-shell; printf '%s' '{junk}' > {S}"); restart(); eq(f"arquivo {name}: as escolhas voltam", until(lambda: [cfg("accent"), cfg("iconSize"), cfg("pinned")], ["#2c6e49", 60, ["foot"]]), ["#2c6e49", 60, ["foot"]])
    sh(f"systemctl --user stop duck-shell; echo '{{\"dark\":\"sim\",\"accent\":[],\"iconSize\":-3,\"motion\":\"x\",\"pinned\":5,\"dockHide\":\"auto\"}}' > {S}"); restart()
    eq("valor sem sentido volta ao de fábrica, os outros ficam", until(lambda: [cfg(k) for k in ("dark", "accent", "iconSize", "motion", "dockHide")], [False, "#a3213f", 52, 1, "auto"]), [False, "#a3213f", 52, 1, "auto"])
    sh("systemctl --user stop duck-shell; echo lixo > ~/.config/duck-shell/desktop.json"); restart(); eq("posição dos ícones estragada não derruba", alive(), True)
    sh("systemctl --user stop duck-shell; rm -f ~/.config/duck-shell/settings* ~/.config/duck-shell/desktop.json"); restart(); eq("sem arquivo, começa do zero", cfg("accent") in (None, "#a3213f"), True)
    # Com o shell aberto: quem grava por fora esvazia o arquivo e só depois preenche. Isso não é estrago.
    for name, first in (("primeiro uso", True), ("com cópia guardada", False)):
        color = "#2c6e49" if first else "#0b679f"
        sh(f"(: > {S}; sleep .3; echo '{{\"accent\":\"{color}\",\"iconSize\":60}}' > {S})"); time.sleep(4.5)
        eq(f"escrever por fora vale, {name}", [cfg("accent"), cfg("iconSize")], [color, 60])
    sh(f"printf '{{ \"acc' > {S}"); eq("estragou com o shell aberto: as escolhas voltam", until(lambda: [cfg("accent"), cfg("iconSize")] if sh(f"python3 -m json.tool {S} >/dev/null 2>&1 && echo ok") else None, ["#0b679f", 60]), ["#0b679f", 60])
    sh("rm -f ~/.config/duck-shell/settings*"); restart()
if part == "broken":
    sh(f"sh {D}/duck-run.sh ok"); eq("guardou a versão boa", sh(f"test -e {D}/duck-shell.good/shell.qml && echo sim"), "sim")
    real = sh(f"realpath {D}/duck-shell"); sh(f"rm -rf /tmp/ruim; cp -rL {D}/duck-shell /tmp/ruim; echo 'isto nao e qml' > /tmp/ruim/shell.qml; ln -sfn /tmp/ruim {D}/duck-shell; systemctl --user restart duck-shell")
    eq("versão que não abre: volta a anterior", until(alive, wait=20), True); eq("usando a reserva", sh(f"realpath {D}/duck-shell").endswith("duck-shell.good"), True); eq("e conta o que houve", said(), True)
    sh(f"systemctl --user stop duck-shell; rm -f $XDG_RUNTIME_DIR/duck-falls; mv {D}/duck-shell.good {D}/guardada; ln -sfn /tmp/ruim {D}/duck-shell; systemctl --user start duck-shell")
    eq("sem reserva: abre um terminal com ajuda", until(lambda: sh("pgrep -f '[n]ao conseguiu|[n]ão conseguiu' | head -1") != "", wait=25), True); time.sleep(9); eq("um terminal só", sh("pgrep -cf '[p]rintf .O que o Duck.*exec'") in ("1", "2", "3"), True); duck("shot", f"shots/crash-rescue-{VM}.png")
    sh(f"systemctl --user stop duck-shell; pkill -f '[c]onseguiu abrir'; ln -sfn {real} {D}/duck-shell; mv {D}/guardada {D}/duck-shell.good; rm -f $XDG_RUNTIME_DIR/duck-falls* $XDG_RUNTIME_DIR/duck-back"); restart(); eq("de volta ao normal", alive(), True)
if part in ("kwin", "lock"):
    get = lambda: sh("timeout 3 busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver GetActive")
    if part == "lock": duck("ipc", "act", "lock"); eq("bloqueou", until(get, "b true"), "b true")
    s, k, a = sh("pgrep -x kwin_wayland_wr"), pid("kwin_wayland"), pid(); sh("sudo -n pkill -SEGV -x kwin_wayland"); t = time.time()
    eq("o KWin caiu e voltou", until(lambda: pid("kwin_wayland") not in ("", k), wait=12), True); eq("o shell também", fresh_pid(a), True); print(f"      em {time.time() - t:.1f} s")
    eq("na mesma sessão", sh("pgrep -x kwin_wayland_wr"), s)
    if part == "lock": time.sleep(1); eq("a tela continua bloqueada", get(), "b true"); duck("shot", f"shots/crash-lock-{VM}.png"); sh("sudo -n loginctl unlock-sessions")
    else: eq("avisa que voltou", said(), True)
end()
