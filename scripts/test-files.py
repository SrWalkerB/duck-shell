#!/usr/bin/env python3
"""Arrastar entre a área de trabalho e o app Arquivos: scripts/test-files.py VM"""
from duck import *
def ls(d): return sh(f"ls ~/{d} | tr '\\n' ' '")
def slow(x, y, x2, y2): do("down", x, y, "glide", x, y, x2, y2, "sleep", 1, "glide", x2, y2, x2 + 6, y2 + 6, "sleep", .4, "up", "sleep", .9)
fresh(); sh("mkdir -p ~/Documents/prova; rm -f ~/Documents/prova/*; echo a > ~/Desktop/fora.txt; echo b > ~/Documents/prova/dentro.txt; gsettings set org.gnome.nautilus.window-state maximized false; gsettings set org.gnome.nautilus.window-state initial-size '(890, 550)'"); time.sleep(.8)
sh("busctl --user call org.freedesktop.FileManager1 /org/freedesktop/FileManager1 org.freedesktop.FileManager1 ShowFolders ass 1 file:///home/dev/Documents/prova ''"); time.sleep(2.5)
place = probe()["cells"]["fora.txt"]; slow(634, 262, 1450, 600); eq("do Arquivos para a área de trabalho move", (ls("Desktop"), ls("Documents/prova")), ("dentro.txt fora.txt", ""))
c = probe()["cells"]; eq("cai onde foi solto, e os outros ficam no lugar", (c.get("dentro.txt"), c["fora.txt"]), ([13, 5], place))
slow(68, 418, 900, 500); eq("da área de trabalho para o Arquivos chega", ls("Documents/prova"), "fora.txt"); print("      na área de trabalho ficou:", ls("Desktop"))
slow(634, 262, probe()["dock"][-1][2] + 82, 845); eq("do Arquivos para a Lixeira da dock", (ls("Documents/prova"), "fora.txt" in sh("ls ~/.local/share/Trash/files")), ("", True))
end()
