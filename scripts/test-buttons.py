#!/usr/bin/env python3
"""Botões das janelas em ícones ou bolinhas, à esquerda ou à direita, e a lupa da barra: scripts/test-buttons.py VM [PASTA DOS PRINTS]"""
import tempfile
from PIL import Image
from duck import *
OUT = Path(sys.argv[2] if len(sys.argv) > 2 else tempfile.mkdtemp())
RED, YELLOW, GREEN, BAR, BARDARK = (232, 96, 76), (234, 177, 61), (95, 184, 90), (253, 244, 238), (53, 34, 43)
def look(name, *points): # cor de cada ponto, com folga porque a tela arredonda
    f = OUT / f"{VM}-buttons-{name}.png"; duck("shot", str(f)); i = Image.open(f).convert("RGB"); return [i.getpixel(p) for p in points]
def near(got, want): return all(abs(a - b) < 12 for g, w in zip(got, want) for a, b in zip(g, w))
def paint(what, name, points, want): got = look(name, *points); eq(what, "certo" if near(got, want) else got, "certo")
def me(): return [("min" if w["minimized"] else "aberta") for w in windows() if w["app"] == "duck-settings"]
def page(): duck("ipc", "open", "settings", "win"); time.sleep(1)
def pick(x, y): do("click", x, y, "sleep", .9)
layout = lambda: sh("gsettings get org.gnome.desktop.wm.preferences button-layout")
L, R = [(334, 89), (356, 89), (378, 89)], [(1266, 89), (1222, 89), (1244, 89)] # fechar, minimizar, maximizar
fresh(); duck("run"); page()
pick(1214, 216); eq("escolher bolinhas", cfg("buttons"), "dots"); paint("à direita, na ordem de sempre", "right", R, [RED, YELLOW, GREEN])
pick(1142, 275); eq("escolher esquerda", (cfg("buttonSide"), layout()), ("left", "'close,minimize,maximize:'")); paint("à esquerda, fechar é a primeira", "left", L + [R[0]], [RED, YELLOW, GREEN, BAR])
do("move", 334, 89, "sleep", .5); paint("o sinal aparece com o mouse em cima", "hover", [(334, 89)], [(58, 16, 21)])
duck("app", "gnome-calculator"); time.sleep(2.5); do("move", 1000, 700, "sleep", .3); paint("no app GTK também, e a janela de trás fica cinza", "gtk", [(644, 134), (666, 134), (688, 134)], [RED, YELLOW, GREEN]); c = look("gtk", (334, 89))[0]; eq("sem cor na janela de trás", max(c) - min(c) < 30, True)
do("click", 644, 134, "sleep", .8); eq("a vermelha fecha o app", [w["app"] for w in windows()], ["duck-settings"])
do("click", 356, 89, "sleep", .8); eq("a amarela minimiza", me(), ["min"]); page()
do("click", 378, 89, "sleep", 1.2); a = look("max", (400, 60))[0]; do("click", 68, 68, "sleep", 1); eq("a verde maximiza e devolve", (near([a], [BAR]), near(look("back", (400, 60)), [BAR])), (True, False))
sh("sed -i 's/\"dark\": false/\"dark\": true/' ~/.config/duck-shell/settings.json"); time.sleep(1.5); paint("no escuro", "dark", L + [R[0]], [RED, YELLOW, GREEN, BARDARK]); sh("sed -i 's/\"dark\": true/\"dark\": false/' ~/.config/duck-shell/settings.json")
duck("run"); page(); paint("continua assim na próxima entrada", "again", L, [RED, YELLOW, GREEN])
do("click", 1195, 151, "sleep", 1.3); eq("voltar ao padrão", (cfg("buttons"), cfg("buttonSide"), layout()), ("icons", "right", "':minimize,maximize,close'")); do("click", 1264, 89, "sleep", .8); eq("e o × volta para a direita", me(), [])
do("click", 1415, 23); eq("a lupa abre a busca rápida", until(lambda: probe()["search"]), True); do("key", "esc"); eq("Esc fecha", until(lambda: probe()["search"], False), False)
end()
