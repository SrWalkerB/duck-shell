#!/usr/bin/env python3
"""Fotos do README, numa VM de teste: scripts/shots-readme.py VM PASTA (depois: magick PNG -quality 86 docs/images/NOME.webp)"""
from duck import *
O = sys.argv[2]; os.makedirs(O, exist_ok=True)
def snap(n): duck("shot", f"{O}/{n}.png")
fresh(); sh("mkdir -p ~/Desktop/Projetos ~/Desktop/Fotos ~/Documents/Viagem ~/Documents/Trabalho ~/Documents/Receitas; echo oi > ~/Desktop/ideias.txt; echo oi > ~/Documents/orçamento.txt; pkill -x gvfsd-trash; pkill -x ptyxis"); time.sleep(.8)
sh("systemd-run --user --quiet --collect foot -W 84x26 sh -c 'fastfetch; exec bash'"); time.sleep(2); do("drag", 700, 216, 330, 104, "sleep", .4)
sh("busctl --user call org.freedesktop.FileManager1 /org/freedesktop/FileManager1 org.freedesktop.FileManager1 ShowFolders ass 1 file:///home/dev/Documents ''"); time.sleep(2.5); do("drag", 1025, 150, 1320, 236, "move", 800, 890, "sleep", .5); snap("desktop")
duck("app", "gnome-calculator"); time.sleep(2); do("hold", "alt", "key", "tab", "sleep", .8); snap("alt-tab"); do("release", "alt", "sleep", .3)
do("key", "meta_l-spc", "sleep", .7, "text", "ca", "sleep", .6); snap("search"); do("key", "esc", "sleep", .3)
duck("ipc", "open", "quick", "''"); time.sleep(.8); snap("quick"); do("key", "esc"); duck("ipc", "open", "apps", "''"); time.sleep(.8); snap("apps"); do("key", "esc", "sleep", .3)
do("key", "print", "sleep", .9); snap("capture"); do("key", "esc", "sleep", .3)
x = next(d[2] for d in probe()["dock"] if d[1] == "foot"); do("move", x - 30, 846, "move", x, 845, "sleep", 1.4); snap("preview"); do("move", 800, 500, "sleep", .6)
duck("ipc", "open", "settings", "look"); time.sleep(1.2); do("click", 835, 262, "move", 800, 890, "sleep", 2.5); snap("settings-dark")
do("click", 1264, 89, "sleep", .6); snap("dark")
