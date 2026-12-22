#!/usr/bin/env python3
"""Configurações: resolução com volta, papel de parede, atalhos e busca: scripts/test-config.py VM"""
from duck import *
def mode(): m = probe()["screens"][0]["mode"]; return f'{m["width"]}x{m["height"]}'
def keys(c, a): return sh(f"busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel shortcut as 4 '{c}' '{a}' '' ''")
fresh(); sh("cp /mnt/project/duck-shell/assets/wallpaper.jpg ~/Pictures/'Foto de teste.jpg'")
duck("ipc", "open", "settings", "screen"); time.sleep(1.3)
do("click", 1190, 240, "sleep", .5, "key", "esc", "sleep", .3); eq("Esc fecha a lista sem trocar", (mode(), status()["settings"]), ("1600x900", "screen"))
do("click", 1190, 240, "sleep", .5, "click", 1190, 385, "sleep", 1); m = mode(); eq("trocar a resolução pede confirmação", (m != "1600x900", until(lambda: probe()["trial"])), (True, True))
do("key", "esc"); eq("Voltar devolve a de antes", until(mode, "1600x900"), "1600x900"); time.sleep(1)
do("click", 1190, 240, "sleep", .5, "click", 1190, 385, "sleep", 1); t = time.time(); eq("sem resposta, volta sozinha", (mode() != "1600x900", until(mode, "1600x900", 18), 11 < time.time() - t < 18), (True, "1600x900", True)); time.sleep(1)
duck("ipc", "open", "settings", "look"); time.sleep(1.2); do("click", 805, 430, "sleep", .8); eq("papel de parede de uma foto", (cfg("wallpaper") or "").split("/")[-1], "Foto de teste.jpg")
eq("tela de bloqueio usa a mesma foto", sh("cmp ~/Pictures/'Foto de teste.jpg' ~/.local/share/plasma/shells/duck.shell/contents/lockscreen/wallpaper.jpg && echo igual"), "igual")
duck("ipc", "open", "settings", "keys"); time.sleep(1.3); b = 1190
do("click", b, 283, "sleep", .4, "key", "meta_l-j", "sleep", .6); eq("trocar um atalho", keys("duck-shell", "search"), "ai 1 268435530")
do("key", "meta_l-j"); eq("o atalho novo funciona", until(lambda: probe()["search"]), True); do("key", "esc", "sleep", .3, "key", "meta_l-spc", "sleep", .5); eq("e o antigo não", probe()["search"], False)
do("click", b, 283, "sleep", .4, "key", "meta_l-e", "sleep", .6); eq("tecla com dono avisa e não troca", keys("duck-shell", "search"), "ai 1 268435530"); do("key", "esc", "sleep", .3)
do("click", 1136, 283, "sleep", .6); eq("voltar ao padrão", keys("duck-shell", "search"), "ai 1 268435488")
do("click", 410, 150, "text", "fundo", "sleep", .4, "key", "ret", "sleep", .6); eq("a busca leva à página", status()["settings"], "look")
duck("ipc", "open", "settings", "desk"); time.sleep(1); do("click", 1175, 467, "sleep", 1); eq("quantas áreas", len(json.loads(duck("ipc", "go", "0"))), 2); do("click", 1236, 467, "sleep", 1); eq("de volta a quatro", len(json.loads(duck("ipc", "go", "0"))), 4)
eq("ferramentas técnicas fora da tela de apps", [a for a in status()["apps"] if a in ("foot-server", "footclient", "assistant", "designer", "linguist", "qdbusviewer", "qv4l2", "qvidcap")], []); eq("e os apps de verdade continuam", "foot" in status()["apps"], True)
end()
