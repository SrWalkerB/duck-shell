#!/usr/bin/env python3
"""Dock: arrastar, menu do botão direito, nomes e muitas janelas: scripts/test-dock.py VM"""
from duck import *
Y = 845
def order(): return [d[1].split(".")[-1] for d in probe()["dock"]]
def x(app): return next(d[2] for d in probe()["dock"] if app in d[1])
def menu(app): do("right", x(app), Y, "sleep", .5); return probe()["menu"]
def wins(app): return [w for w in windows() if app in w["app"]]
fresh(); time.sleep(.5); o = order(); a, b = o[0], o[2]
do("drag", x(a), Y, x(b) + 12, Y - 5, "sleep", .7); want = [o[1], o[2], o[0], *o[3:]]; eq("arrastar muda a ordem", until(order, want), want)
sh("systemctl --user restart duck-shell; sleep 3"); eq("a ordem continua depois de reiniciar", until(order, want), want)
p = x(b); do("down", p, Y, "glide", p, Y, p + 200, Y, "key", "esc", "sleep", .4, "up", "sleep", .5); eq("Esc cancela o arraste", (order(), windows()), (want, []))
do("click", x("Calculator"), Y); eq("clique curto abre", until(lambda: len(wins("Calculator")), 1, 6), 1); time.sleep(.6)
m = menu("Calculator"); eq("menu com o app aberto", [t for t in ("Nova janela", "Tirar da dock", "Minimizar", "Maximizar", "Mandar para a área 2", "Fechar") if t not in m], [])
choose("Mandar para a área 2"); eq("a janela saiu daqui", wins("Calculator")[0]["active"], False); do("click", x("Calculator"), Y, "sleep", 1.2); eq("clicar no ícone vai atrás dela na área 2", (json.loads(duck("ipc", "state"))["desktop"], wins("Calculator")[0]["active"]), (1, True)); duck("ipc", "go", "0"); time.sleep(.6)
menu("Calculator"); choose("Fechar"); eq("Fechar fecha", until(lambda: len(wins("Calculator")), 0, 6), 0); time.sleep(.6)
menu("Calculator"); choose("Tirar da dock"); eq("tirar da dock", until(lambda: "Calculator" in order(), False), False)
duck("app", "gnome-calculator"); time.sleep(1.5); menu("Calculator"); choose("Fixar na dock"); eq("fixar de volta", "org.gnome.Calculator" in cfg("pinned"), True)
sh("sed -i 's/\"dockNames\": false/\"dockNames\": true/' ~/.config/duck-shell/settings.json"); duck("app", *["foot"] * 9, wait=40); time.sleep(1.5); d = probe()["dock"]
eq("com nomes, cada janela tem o seu lugar e tudo cabe", (len([i for i in d if i[1] == "foot"]), d[0][2] > 20, d[-1][2] < 1500), (9, True, True))
do("click", next(i[2] for i in d if i[1] == "foot"), Y, "sleep", .5); eq("clicar no nome traz aquela janela", [w["app"] for w in windows() if w["active"]], ["foot"])
end()
