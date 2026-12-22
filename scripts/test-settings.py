#!/usr/bin/env python3
"""Abre as Configurações pela engrenagem e mexe nelas com o mouse: scripts/test-settings.py VM"""
import json, os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent; VM = sys.argv[1]; bad = 0
def run(*a): return subprocess.run([ROOT / a[0], *a[1:]], capture_output=True, text=True, timeout=25, env={**os.environ, "VM_NAME": VM}).stdout
def duck(*a): return run("scripts/duck.sh", VM, *a)
def do(*a): run("scripts/qmp.py", *map(str, a))
def st(): return json.loads(duck("ipc", "status"))
def cfg(k): return json.loads(duck("sh", "cat ~/.config/duck-shell/settings.json") or "{}").get(k)
def wins(): return [("ativa" if w["active"] else "min" if w["minimized"] else "atrás") for w in json.loads(duck("ipc", "state"))["windows"] if w["app"] == "duck-settings"]
def eq(n, got, want):
    global bad; ok = got == want; bad += not ok; print("ok   " if ok else "FALHA", f"{n}: {got}" + ("" if ok else f" (esperado {want})"))
duck("sh", "pkill gnome-calculato; pkill -x foot; pkill nautilus; mkdir -p ~/.config/duck-shell; echo '{\"welcomed\": true, \"language\": \"pt_BR\"}' > ~/.config/duck-shell/settings.json; systemctl --user restart duck-shell; sleep 2.5")
do("click", 1538, 23, "sleep", .1); do("key", "esc", "sleep", .4)
duck("ipc", "open", "quick", "''"); do("sleep", .5, "click", 1503, 384, "sleep", 1.2); eq("engrenagem do painel rápido abre", (st()["settings"], st()["open"], wins()), ("look", "", ["ativa"]))
do("click", 835, 262, "sleep", 1.2); eq("tema escuro", (cfg("dark"), duck("sh", "gsettings get org.gnome.desktop.interface color-scheme").strip()), (True, "'prefer-dark'")); do("click", 650, 262, "sleep", 1); eq("tema claro", cfg("dark"), False)
do("click", 739, 585, "sleep", .6); eq("cor de destaque", cfg("accent"), "#0b679f"); do("click", 1195, 151, "sleep", .6); eq("voltar ao padrão", cfg("accent"), "#a3213f")
do("click", 375, 481, "sleep", .6); eq("abre a página Dock", st()["settings"], "dock"); y = 275
do("click", 1190, y, "sleep", .6); eq("tamanho dos ícones", cfg("iconSize") > 60, True); do("click", 1195, 151, "sleep", .6)
do("click", 375, 330, "sleep", .6); do("click", 1235, 467, "sleep", 1.2); eq("luz noturna pela página Tela", duck("sh", "busctl --user get-property org.kde.KWin /org/kde/KWin/NightLight org.kde.KWin.NightLight running").strip(), "b true"); do("click", 1235, 467, "sleep", .8)
do("click", 1176, 89, "sleep", .8); eq("minimiza", wins(), ["min"])
do("click", 34, 23, "sleep", .8); eq("apps abre", st()["open"], "apps"); do("click", 567, 602, "sleep", 1); eq("engrenagem dos apps traz a janela de volta", wins(), ["ativa"])
do("click", 1264, 89, "sleep", .8); eq("× fecha", (st()["settings"], wins()), ("", []))
eq("está na lista de apps", "duck-settings" in st()["apps"], True)
log = [l for l in duck("log").splitlines() if "ERROR" in l or "TypeError" in l or "ReferenceError" in l]; eq("sem erro no log", log, [])
sys.exit(bad > 0)
