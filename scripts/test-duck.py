#!/usr/bin/env python3
"""Testa o Duck Shell com mouse de verdade numa VM: scripts/test-duck.py kwin|fedora [PASTA DOS PRINTS]"""
import json, os, subprocess, sys, tempfile
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent; VM = sys.argv[1]; OUT = Path(sys.argv[2] if len(sys.argv) > 2 else tempfile.mkdtemp())
def run(*a): return subprocess.run([ROOT / a[0], *a[1:]], capture_output=True, text=True, timeout=25, env={**os.environ, "VM_NAME": VM}).stdout
def duck(*a): return run("scripts/duck.sh", VM, *a)
def mouse(*a): run("scripts/qmp.py", *map(str, a))
def state(): return json.loads(duck("ipc", "state"))
def win(app): return [("ativa" if w["active"] else "min" if w["minimized"] else "aberta") for w in state()["windows"] if app in w["app"]]
bad = 0
def eq(name, got, want):
    global bad; ok = got == want; bad += not ok; print("ok   " if ok else "FALHA", f"{name}: {got}" + ("" if ok else f" (esperado {want})"))
def at(i): n = 5; w = n * 58 + 8 * (n + 2) + 1 + 58 + 28; return 800 - w / 2 + i * 66 + 29  # centro do ícone i na dock padrão
Y = 845
# a dock com cinco apps, mesmo que a VM tenha outros (o test-term deixa o ptyxis instalado)
duck("sh", "pkill gnome-calculato; pkill -x foot; pkill nautilus; echo '{ \"welcomed\": true, \"pinned\": [\"org.gnome.Nautilus\",\"foot\",\"org.gnome.TextEditor\",\"org.gnome.Calculator\",\"duck-settings\"] }' > ~/.config/duck-shell/settings.json; sleep .5"); duck("run")
mouse("move", 300, 400)
eq("sem janelas", state()["windows"], [])
mouse("click", int(at(3)), Y, "sleep", 2.2, "move", 300, 400); eq("clique abre o app", win("Calculator"), ["ativa"])
mouse("click", int(at(3)), Y, "sleep", .7); eq("clique de novo minimiza", win("Calculator"), ["min"])
mouse("click", int(at(3)), Y, "sleep", .7); eq("e volta", win("Calculator"), ["ativa"])
mouse("click", int(at(1)), Y, "sleep", 1.5, "move", 300, 400, "sleep", .5); duck("sh", "setsid foot >/dev/null 2>&1 </dev/null & sleep 1.2"); eq("dois terminais", len(win("foot")), 2)
mouse("move", int(at(1)), Y, "sleep", 1.3); duck("shot", str(OUT / f"{VM}-preview.png"))
mouse("move", int(at(1)) - 20, 700, "sleep", .1, "click", int(at(1)) - 116, 700, "sleep", .7); a = win("foot"); eq("miniatura traz a janela", a.count("ativa"), 1)
mouse("move", 300, 400, "sleep", .6, "move", int(at(1)), Y, "sleep", 1, "move", int(at(1)) + 60, 650, "click", int(at(1)) + 211, 629, "sleep", .9); eq("× fecha a janela", len(win("foot")), 1)
mouse("move", 300, 400, "sleep", .5, "click", 113, 23, "sleep", .8); eq("troca de área", state()["desktop"], 1)
mouse("click", 75, 23, "sleep", .8); eq("volta para a área 1", state()["desktop"], 0)
def dock_visible():
    f = OUT / f"{VM}-hide.png"; duck("shot", str(f))
    return subprocess.run(["magick", str(f), "-crop", "1x1+%d+875" % (at(0) - 32), "-format", "%[hex:u.p{0,0}]", "info:"], capture_output=True, text=True).stdout
base = dock_visible(); duck("ipc", "hide", "auto"); mouse("move", 300, 400, "sleep", .9); eq("escondida", dock_visible() != base, True)
mouse("move", 800, 899, "sleep", .7); eq("encostar traz de volta", dock_visible() == base, True); duck("ipc", "hide", "never")
def corner():
    f = OUT / f"{VM}-sd.png"; duck("shot", str(f))
    return [subprocess.run(["magick", str(f), "-crop", f"1x1+{x}+{y}", "-format", "%[hex:u.p{0,0}]", "info:"], capture_output=True, text=True).stdout for x, y in ((100, 500), (800, 300), (int(at(0)) - 32, 875))]
SHOW = int(at(4)) + 29 + 8 + 1 + 8 + 58 + 8 + 14
mouse("move", 300, 400, "sleep", .3); a = corner(); mouse("click", SHOW, Y, "sleep", 1, "move", 300, 400, "sleep", .3); b = corner()
eq("mostrar a área de trabalho tira só as janelas", [x == y for x, y in zip(a, b)], [True, False, True])
mouse("click", SHOW, Y, "sleep", 1, "move", 300, 400, "sleep", .3); eq("e devolve", corner() == a, True)
log = [l for l in duck("log").splitlines() if "ERROR" in l or "TypeError" in l or "ReferenceError" in l]; eq("sem erro no log", log, [])
sys.exit(bad > 0)
