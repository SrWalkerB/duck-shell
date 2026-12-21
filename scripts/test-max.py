#!/usr/bin/env python3
"""Até onde vai a janela maximizada com a dock sempre visível e com ela escondida, já desde a entrada: scripts/test-max.py VM"""
import tempfile
from PIL import Image
from duck import *
def bottom(): # última linha da tela que ainda é janela do terminal, na coluna da esquerda, longe da dock
    f = tempfile.mktemp(suffix=".png"); duck("shot", f); i = Image.open(f).convert("RGB"); os.unlink(f)
    dark = [y for y in range(200, i.height) if max(i.getpixel((60, y))) < 60]; return i.height - 1 - dark[-1] if dark else -1
def start(**k): sh("pkill -x foot; echo '" + json.dumps(k) + "' > ~/.config/duck-shell/settings.json; systemctl --user restart duck-shell; sleep 3")
def maximized(): duck("app", "foot"); time.sleep(1.2); sh("busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut s 'Window Maximize'"); time.sleep(.8); return bottom()
fresh()
start(dockHide="auto", iconSize=58); eq("dock escondida desde a entrada: a janela vai até embaixo", maximized(), 0)
duck("ipc", "hide", "never"); time.sleep(.8); eq("dock visível: a janela para antes dela", bottom(), 114)
duck("ipc", "hide", "auto"); time.sleep(.8); eq("esconder de novo devolve o espaço", bottom(), 0)
do("move", 800, 899, "sleep", .8); eq("a dock volta por cima, sem mexer na janela", bottom(), 0); do("move", 400, 400)
start(dockHide="never", iconSize=58); eq("dock visível desde a entrada: a janela para antes dela", maximized(), 114)
start(dockHide="max", iconSize=58); eq("escondida só com janela maximizada: vai até embaixo", maximized(), 0)
sh("pkill -x foot"); end()
