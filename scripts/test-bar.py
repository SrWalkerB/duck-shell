#!/usr/bin/env python3
"""Testa a barra de cima e os painéis com mouse e teclado de verdade: scripts/test-bar.py kwin|ftest [PASTA DOS PRINTS]"""
import json, os, subprocess, sys, tempfile, time
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent; VM = sys.argv[1]; OUT = Path(sys.argv[2] if len(sys.argv) > 2 else tempfile.mkdtemp())
def run(*a): return subprocess.run([ROOT / a[0], *a[1:]], capture_output=True, text=True, timeout=25, env={**os.environ, "VM_NAME": VM}).stdout
def duck(*a): return run("scripts/duck.sh", VM, *a)
def sh(c): return duck("sh", c).strip()
def do(*a): run("scripts/qmp.py", *map(str, a))
def st(): return json.loads(duck("ipc", "status"))
def shot(n): duck("shot", str(OUT / f"{VM}-{n}.png"))
bad = 0
def eq(name, got, want):
    global bad; ok = got == want; bad += not ok; print("ok   " if ok else "FALHA", f"{name}: {got}" + ("" if ok else f" (esperado {want})"), flush=True)
def until(f, want=True, wait=5): # com o PC carregado a resposta atrasa; passa quando chega, e conta se demorou
    t = time.time()
    while (v := f()) != want and time.time() - t < wait: time.sleep(.2)
    if time.time() - t > 1.5: print(f"      demorou {time.time() - t:.1f} s")
    return v
night = lambda: sh("busctl --user get-property org.kde.KWin /org/kde/KWin/NightLight org.kde.KWin.NightLight running")
def vol(): return round(float((sh("wpctl get-volume @DEFAULT_AUDIO_SINK@").split() + ["0", "0"])[1]) * 100)
APPS, CLOCK, QUICK, POWER = (34, 23), (800, 23), (1514, 23), (1566, 23)
TILE = lambda c, r: (1307 + 174 * c, 93 + 66 * r)
sh("pkill gnome-calculato; pkill -x foot; mkdir -p ~/.config/duck-shell; echo '{\"welcomed\": true, \"language\": \"pt_BR\"}' > ~/.config/duck-shell/settings.json; wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ 40%"); duck("run")
do("click", *APPS, "sleep", .6); eq("botão de apps abre", st()["open"], "apps")
do("text", "calc", "sleep", .4); shot("search"); do("key", "ret", "sleep", .5); eq("buscar e Enter abre o app", until(lambda: "Calculator" in duck("ipc", "state"), wait=8), True); eq("e fecha o painel", st()["open"], "")
eq("app abre separado do shell", "app-duck-org.gnome.Calculator" in sh("systemctl --user list-units 'app-*.scope' --no-legend"), True)
do("click", *CLOCK, "sleep", .5); eq("relógio abre o calendário", st()["open"], "cal"); do("click", *QUICK, "sleep", .5); eq("trocar direto de painel", st()["open"], "quick")
do("click", *TILE(0, 1), "sleep", .3); eq("não perturbe", st()["dnd"], True)
sh("notify-send -a Teste Quieto"); eq("aviso fica só na lista", (st()["toasts"], st()["notices"]), (0, ["Quieto"])); do("click", *TILE(0, 1), "sleep", .3)
do("click", *TILE(1, 1), "sleep", .3); eq("luz noturna liga no KWin", until(night, "b true"), "b true"); do("click", *TILE(1, 1), "sleep", .3)
eq("e desliga", until(night, "b false"), "b false")
do("click", *TILE(0, 2), "sleep", 2.2); eq("tema escuro nos apps e nas janelas", sh("gsettings get org.gnome.desktop.interface color-scheme; kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme").split(), ["'prefer-dark'", "__aurorae__svg__DuckDark"]); shot("dark"); do("click", *TILE(0, 2), "sleep", 1.5)
a = st()["layout"]; do("click", *TILE(1, 2), "sleep", .8); b = st(); eq("troca o teclado", (a, b["layout"], len(b["layouts"])), (0, 1, 2)); do("click", *TILE(1, 2), "sleep", .3)
do("click", 1420, 283, "sleep", .4); v = vol(); eq("controle de volume", 60 < v < 85, True); sh("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0"); shot("quick"); do("click", 1330, 325, "sleep", .4); m = sh("wpctl get-volume @DEFAULT_AUDIO_SOURCE@"); eq("controle do microfone", .25 < float(m.split()[1]) < .5, True); do("click", 1233, 325, "sleep", .4); eq("ícone silencia o microfone", "MUTED" in sh("wpctl get-volume @DEFAULT_AUDIO_SOURCE@"), True); do("click", 1233, 325)
do("key", "esc", "sleep", .4); eq("Esc fecha", st()["open"], "")
duck("ipc", "go", "0"); time.sleep(.5); do("wheel", 75, 22, "down", "wheel", 113, 22, "down", "sleep", .5); eq("rolar sobre os números não troca de área", json.loads(duck("ipc", "state"))["desktop"], 0)
do("wheel", *QUICK, "down", "sleep", .3); shot("osd"); eq("roda na barra abaixa", v - vol() in (4, 5, 6), True); v = vol()
do("key", "volumeup", "sleep", .5); eq("tecla de aumentar", vol() - v in (4, 5, 6), True); do("key", "audiomute", "sleep", .5); eq("tecla de silenciar", st()["muted"], True); do("key", "audiomute")
sh("notify-send -a Teste -A abrir=Abrir Oi 'Tudo certo' >/tmp/act 2>&1 & sleep .6"); eq("aviso aparece no canto", st()["toasts"], 1); shot("toast"); do("click", 1268, 165, "sleep", .5); eq("botão do aviso responde ao app", sh("cat /tmp/act"), "abrir")
sh("systemd-run --user --scope --quiet --collect --unit=app-duck-foot-1.scope foot --server >/dev/null 2>&1 & sleep .5"); duck("ipc", "open", "back", "''"); time.sleep(.8); s = st(); eq("app sem janela aparece", [x["app"] for x in s["background"]], ["foot"]); shot("background")
do("click", 1549, 122, "sleep", .8); eq("e dá para encerrar", (st()["background"], sh("pgrep -fc 'foot --serve[r]'")), ([], "0"))
do("click", 400, 600, "sleep", .4); eq("clicar fora fecha", st()["open"], ""); do("click", *POWER, "sleep", .5); eq("botão de desligar pergunta antes", st()["open"], "power"); do("key", "esc", "sleep", .3); eq("Esc cancela", st()["open"], "")
log = [l for l in duck("log").splitlines()[-40:] if "ERROR" in l or "TypeError" in l or "ReferenceError" in l]; eq("sem erro no log", log, [])
sys.exit(bad > 0)
