#!/usr/bin/env python3
"""Erros já corrigidos que não podem voltar: scripts/test-regress.py VM"""
import io
from PIL import Image
from duck import *
def light(x, y): # o painel está mesmo desenhado ali? compara com a tela sem painel
    return Image.open(io.BytesIO(subprocess.run([ROOT / "scripts/duck.sh", VM, "sh", "timeout 15 bash /mnt/project/scripts/shot.sh"], capture_output=True, timeout=30).stdout)).convert("RGB").getpixel((x, y))
def area(): return json.loads(duck("ipc", "state") or "{}").get("desktop")
fresh(); sh("mkdir -p ~/Desktop/um; echo oi > ~/Desktop/nota.txt"); time.sleep(1.2)
bare = light(1400, 120)
do("key", "meta_l-s", "sleep", .6); shown = light(1400, 120); do("key", "esc", "sleep", .02, "key", "meta_l-s", "sleep", .7)
eq("painel reaberto enquanto sumia aparece de novo", (status()["open"], sum(abs(a - b) for a, b in zip(light(1400, 120), shown)) < 30, shown != bare), ("quick", True, True)); do("key", "esc", "sleep", .4)
at = lambda k: (lambda c: (14 + c[0] * 108 + 54, 58 + c[1] * 108 + 34))(probe()["cells"][k])
do("click", *at("nota.txt"), "hold", "ctrl", "click", *at(":documents"), "release", "ctrl", "key", "f2", "sleep", .4); eq("F2 renomeia o arquivo, e não a pasta Documentos marcada junto", probe()["naming"], "nota.txt"); do("key", "esc", "sleep", .2, "click", 1000, 700)
do("click", *at("um"), "hold", "ctrl", "click", *at("nota.txt"), "release", "ctrl", "key", "ret"); eq("abrir uma pasta e um texto juntos abre os dois", (until(lambda: sorted(w["app"] for w in windows()), ["org.gnome.Nautilus", "org.gnome.TextEditor"], 10), probe()["said"]), (["org.gnome.Nautilus", "org.gnome.TextEditor"], "")); sh("pkill nautilus; pkill -f [g]nome-text-editor"); until(windows, [])
do("key", "meta_l-spc", "sleep", .5, "key", "meta_l-e"); eq("Super + E com a busca aberta fecha a busca", (until(lambda: len(windows()), 1, 8), probe()["search"]), (1, False)); sh("pkill nautilus"); until(windows, [])
duck("app", "gnome-text-editor"); until(lambda: len(windows()), 1, 8); time.sleep(1); do("key", "ctrl-o", "sleep", 1.5); eq("com a caixa Abrir na frente, o app continua marcado como em uso", [w["active"] for w in windows()], [True]); do("key", "esc", "sleep", .5); sh("pkill -f [g]nome-text-editor"); until(windows, [])
duck("app", "gnome-calculator"); until(lambda: len(windows()), 1, 8); do("click", 113, 23, "sleep", .8); was = area()
sh("sudo -n systemctl restart getty@tty1; sleep 1"); until(lambda: '"dock"' in duck("ipc", "probe"), wait=25); time.sleep(2); eq("sair na área 2 e entrar de novo: a barra mostra a 2", (was, area()), (1, 1)); do("click", 75, 23, "sleep", .5); eq("e volta para a 1", area(), 0)
end()
