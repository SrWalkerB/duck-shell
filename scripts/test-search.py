#!/usr/bin/env python3
"""Busca rápida pelo teclado: scripts/test-search.py VM"""
from duck import *
def ask(text, *more): do("key", "meta_l-spc", "sleep", .7, "text", text, "sleep", .7, *(more or ("key", "ret")), "sleep", .5)
apps = lambda: sorted({w["app"] for w in windows()})
fresh(); sh("mkdir -p ~/Documents/festa; echo oi > ~/Documents/festa/convite.txt")
do("key", "meta_l-spc"); eq("Super + Espaço abre", until(lambda: probe()["search"]), True)
do("key", "esc"); eq("Esc fecha", until(lambda: probe()["search"], False), False)
ask("calcul"); eq("abre um app", until(apps, ["org.gnome.Calculator"]), ["org.gnome.Calculator"])
do("click", 40, 700); duck("app", "foot"); time.sleep(1); ask("calcul", "key", "down", "key", "ret"); eq("seta + Enter vai para a janela aberta", until(lambda: [w["app"] for w in windows() if w["active"]], ["org.gnome.Calculator"]), ["org.gnome.Calculator"])
ask("papel de"); eq("acha uma configuração", until(lambda: status()["settings"], "look"), "look")
ask("desligar o nao"); eq("faz uma ação, sem precisar de acento", until(lambda: cfg("dnd")), True); ask("desligar o nao")
do("key", "meta_l-spc", "sleep", .7, "key", "1", "key", "2", "key", "shift-8", "key", "3", "sleep", .4, "key", "ret"); eq("faz conta e copia", (until(lambda: probe()["said"], "36 copiado"), "texto 36" in sh("timeout 6 python3 /mnt/project/scripts/clip.py")), ("36 copiado", True))
ask("convite"); eq("acha e abre um arquivo", until(lambda: "org.gnome.TextEditor" in apps(), wait=6), True)
sh("pkill -f [g]nome-text-editor"); ask("nova pasta"); eq("ação cria pasta já renomeando", until(lambda: probe()["naming"], "Nova pasta"), "Nova pasta"); do("key", "esc")
sh("pkill -f [f]irefox; true"); ask("zzyy qwk"); eq("pesquisa na web", until(lambda: any("irefox" in a for a in apps()), wait=15), True); sh("pkill -f [f]irefox; true")
end()
