#!/usr/bin/env python3
"""Print de tela pelo teclado e pelo mouse: scripts/test-shot.py VM"""
from duck import *
DIR = '"$HOME/Pictures/Capturas de tela"'
def last(): return sh(f"cd {DIR} && f=$(ls -t | head -1); python3 -c 'import struct,sys; d=open(sys.argv[1],\"rb\").read(33); print(*struct.unpack(\">II\", d[16:24]), d[25])' \"$f\"")
def count(): return int(sh(f"ls {DIR} 2>/dev/null | wc -l") or 0)
def clip(): return sh("timeout 6 python3 /mnt/project/scripts/clip.py")
fresh(); sh(f"rm -rf {DIR}"); duck("app", "gnome-calculator"); time.sleep(1.5)
do("key", "print"); eq("Print abre a escolha", until(lambda: probe()["capture"], "area"), "area")
do("key", "esc"); eq("Esc cancela sem salvar", (until(lambda: probe()["capture"], ""), count()), ("", 0))
do("key", "print", "sleep", 1, "drag", 300, 200, 900, 600); eq("pedaço tem o tamanho arrastado", (until(count, 1), last()), (1, "600 400 2"))
eq("pedaço copiado como imagem", "image/png" in clip(), True)
do("key", "print", "sleep", 1, "click", 300, 300, "sleep", .3); eq("clique sem arrastar não tira print", probe()["capture"], "area")
do("key", "tab", "sleep", .2, "click", 800, 300); n = until(count, 2); w = last().split(); eq("janela sai com cantos transparentes", (n, w[2], 300 < int(w[0]) < 500), (2, "6", True))
do("key", "print", "sleep", 1, "key", "ret"); eq("Enter pega a tela inteira", (until(count, 3), last()), (3, "1600 900 2"))
do("sleep", 1.1, "key", "shift-print"); eq("Shift + Print direto", (until(count, 4), last()), (4, "1600 900 2"))
eq("tela inteira copiada", "image/png" in clip(), True)
do("sleep", 1.1, "click", 800, 131, "key", "alt-print"); n = until(count, 5); w2 = last().split(); eq("Alt + Print pega a janela em uso", (n, w2), (5, w))
eq("aviso com o print aparece", until(lambda: "Print copiado e salvo" in status()["notices"]), True)
end()
