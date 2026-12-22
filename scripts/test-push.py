#!/usr/bin/env python3
"""Arrastar para o topo maximiza, e a dock escondida não perde cliques: scripts/test-push.py VM"""
import tempfile
from PIL import Image
from duck import *
F = tempfile.mktemp(suffix=".png")
def pix(*p): duck("shot", F); return Image.open(F).convert("RGB").getpixel(p)
def bar(): return max(pix(5, 500)) < 80 # maximizada, a lateral escura das Configurações chega ao canto da tela
def me(app="duck-settings"): return [("min" if w["minimized"] else "ativa" if w["active"] else "atrás") for w in windows() if w["app"] == app]
def page(): duck("ipc", "open", "settings", "look"); time.sleep(1)
def drag(y): do("down", 600, 143, "glide", 600, 143, 800, y, "up", "sleep", .6); m = bar(); do("key", "alt-f4", "sleep", .6); page(); return m
fresh(); sh("""echo '{"dark":true,"buttons":"dots","dockHide":"auto","iconSize":58}' > ~/.config/duck-shell/settings.json"""); time.sleep(1.2); duck("run"); page()
eq("para o topo maximiza: na borda, na barra e empurrando logo abaixo dela", [drag(y) for y in (0, 45, 58)], [True] * 3)
eq("só encostar na barra não maximiza", drag(66), False)
do("down", 600, 143, "glide", 600, 143, 800, 56, "sleep", .5); on = pix(300, 56); do("glide", 800, 56, 800, 400, "sleep", .5); off = pix(300, 56); do("up", "sleep", .5)
eq("a prévia aparece ao empurrar e some ao recuar", (min(on) > 200, min(off) > 200), (True, False)); eq("e recuar não maximiza", bar(), False)
do("key", "alt-f4", "sleep", .6); page(); do("click", 1244, 143, "sleep", 1); do("click", 1532, 68, "sleep", .7); eq("maximizada, a amarela minimiza", me(), ["min"]); page()
x = next(d[2] for d in probe()["dock"] if d[0] == "duck-settings"); got = []
for wait in (.5, .7, .9, 1.2, .6, .8): do("move", 800, 500, "move", x, 899, "sleep", wait, "click", x, 850, "sleep", .7); got += me()
eq("dock escondida: cada clique no ícone vale", got, ["min", "ativa"] * 3)
do("key", "alt-f4", "sleep", .5); eq("sem janela, tudo limpo", me(), [])
end()
