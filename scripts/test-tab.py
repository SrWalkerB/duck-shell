#!/usr/bin/env python3
"""Alt + Tab: ordem de uso, mouse parado, miniaturas: scripts/test-tab.py VM"""
from duck import *
import io
def active(): return next((w["app"] for w in windows() if w["active"]), "")
def pixel(x, y): return sh(f"python3 /mnt/project/scripts/shot.py > /tmp/s.png; python3 /mnt/project/scripts/pixel.py /tmp/s.png {x} {y}")
fresh(); duck("app", "gnome-text-editor"); time.sleep(2); duck("app", "foot"); time.sleep(1); duck("app", "gnome-calculator"); time.sleep(2)
eq("a última aberta está na frente", active(), "org.gnome.Calculator")
do("hold", "alt", "key", "tab", "sleep", .1, "release", "alt", "sleep", .4); eq("um toque volta para a anterior", active(), "foot")
do("hold", "alt", "key", "tab", "sleep", .1, "release", "alt", "sleep", .4); eq("outro toque volta de novo", active(), "org.gnome.Calculator")
do("move", 800, 450, "hold", "alt", "key", "tab", "key", "tab", "sleep", .8); c = [pixel(800 + 258 * i, 353) for i in (-1, 0, 1)]
do("release", "alt", "sleep", .4); eq("dois Tab: a menos usada, com o mouse parado no meio", active(), "org.gnome.TextEditor"); eq("a terceira é a marcada na tela", [p == "163 33 63" for p in c], [False, False, True])
do("move", 800, 450, "hold", "alt", "key", "tab", "sleep", .7, "move", 540, 440, "move", 545, 445, "sleep", .2, "click", 545, 445, "sleep", .3, "release", "alt", "sleep", .4); eq("clicar em uma miniatura escolhe", active(), "org.gnome.TextEditor")
do("hold", "alt", "key", "tab", "sleep", .5, "key", "esc", "release", "alt", "sleep", .4); eq("Esc cancela", active(), "org.gnome.TextEditor")
eq("o KWin aceitou o nosso desenho", sh("grep -ciE 'tabbox.*(fail|error|not load)' /tmp/compositor.log"), "0")
end()
