"""Ajudas dos testes: falar com a VM (argumento do script), mexer no mouse e no teclado e conferir."""
import json, os, subprocess, sys, time
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent; VM = sys.argv[1]; bad = 0; total = 0
def run(*a, wait=20, data=None):
    try: return subprocess.run([ROOT / a[0], *a[1:]], capture_output=True, text=True, timeout=wait, input=data, env={**os.environ, "VM_NAME": VM}).stdout
    except subprocess.TimeoutExpired: return ""
def duck(*a, **k): return run("scripts/duck.sh", VM, *a, **k)
def sh(cmd): return duck("sh", cmd).strip()
def do(*a): run("scripts/qmp.py", *map(str, a), wait=40)
def probe(): return json.loads(duck("ipc", "probe") or "{}")
def status(): return json.loads(duck("ipc", "status") or "{}")
def windows(): return json.loads(duck("ipc", "state") or '{"windows": []}')["windows"]
def cfg(k): return json.loads(sh("cat ~/.config/duck-shell/settings.json") or "{}").get(k)
def eq(name, got, want):
    global bad, total; ok = got == want; bad += not ok; total += 1
    print("ok   " if ok else "FALHA", f"{name}: {got}" + ("" if ok else f" (esperado {want})"), flush=True)
def until(f, want=True, wait=4):
    end = time.time() + wait
    while (v := f()) != want and time.time() < end: time.sleep(.25)
    return v
def choose(text): # item do menu aberto, pelo teclado
    m = probe()["can"]; do(*["key", "down"] * (m.index(text) + 1), "key", "ret", "sleep", .5)
def fresh(): # escolhas de fábrica, sem apps abertos e com a área de trabalho vazia
    sh("sudo -n loginctl unlock-sessions; pkill -x foot; pkill nautilus; pkill -f [g]nome-calculator; pkill -f [g]nome-text-editor; chmod -R u+w ~/Desktop; rm -rf ~/.config/duck-shell/settings.json ~/.config/duck-shell/desktop.json ~/Desktop/*; mkdir -p ~/.config/duck-shell; echo '{\"welcomed\": true, \"language\": \"pt_BR\"}' > ~/.config/duck-shell/settings.json; rm -rf ~/.local/share/Trash/files/* ~/.local/share/Trash/info/*; systemctl --user reset-failed duck-shell; systemctl --user restart duck-shell; sleep 2.5")
    do("move", 1000, 700)
def end():
    log = [l[-200:] for l in duck("log").splitlines() if "ERROR" in l or "TypeError" in l or "ReferenceError" in l or "Unable to assign" in l]
    eq("sem erro no log", log, []); print(f"{total - bad}/{total} em {VM}"); sys.exit(bad > 0)
