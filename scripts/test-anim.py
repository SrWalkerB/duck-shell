#!/usr/bin/env python3
"""Animações das janelas: o nosso efeito no lugar dos do KDE, a escolha de velocidade e quadros no meio do caminho: scripts/test-anim.py VM"""
import io, tarfile, threading
from PIL import Image, ImageChops
from duck import *
def loaded(e): return sh(f"busctl --user call org.kde.KWin /Effects org.kde.kwin.Effects isEffectLoaded s {e}")
def factor(): return sh("kreadconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor")
def filmed(secs, action):
    """Filma a tela enquanto action() acontece e conta os quadros que não são nem o começo nem o fim."""
    box = {}
    t = threading.Thread(target=lambda: box.update(tar=subprocess.run([ROOT / "scripts/duck.sh", VM, "sh", f"python3 /mnt/project/scripts/film.py {secs}"], capture_output=True, timeout=60).stdout))
    t.start(); time.sleep(.9); action(); t.join()
    tf = tarfile.open(fileobj=io.BytesIO(box.get("tar", b"")))
    frames = [Image.open(tf.extractfile(m)).convert("L").crop((150, 40, 650, 380)) for m in sorted(tf.getmembers(), key=lambda m: int(m.name.split(".")[0]))]
    for f in frames: f.paste(0, (76, 57, 424, 80)) # a primeira linha do terminal, que ele escreve um pouco depois de abrir
    if not frames: return -1
    if len(frames) < 3: return 0 # a filmagem só guarda quadros que mudaram
    differs = lambda a, b: ImageChops.difference(a, b).point(lambda v: 255 if v > 24 else 0).getbbox() is not None
    return sum(differs(f, frames[0]) and differs(f, frames[-1]) for f in frames[1:-1])
open_foot = lambda: duck("app", "foot")
close_foot = lambda: sh("pkill -x foot")

fresh(); Y = 741 if until(lambda: probe().get("blur"), wait=6) else 682 # sem desfoque não há a linha de opacidade
eq("o nosso efeito está ligado", loaded("duck-windows"), "b true")
eq("os do KDE que fariam o mesmo estão desligados", [loaded(e) for e in ("scale", "squash", "maximize")], ["b false"] * 3)
duck("ipc", "open", "settings", "look"); time.sleep(1.3)
do("click", 1220, Y, "sleep", 1); eq("Lentas deixa tudo mais demorado", factor(), "1.6")
do("click", 984, Y, "sleep", 1); eq("Nenhuma tira as animações", factor(), "0")
eq("e fica guardado", cfg("motion"), 0)
do("key", "alt-f4", "sleep", .8)
n = filmed(2.2, open_foot); eq("sem animação a janela aparece de uma vez", f"{n} quadros no meio" if 0 <= n <= 1 else n, f"{n} quadros no meio")
time.sleep(.5); n = filmed(1.8, close_foot); eq("e some de uma vez", f"{n} quadros no meio" if 0 <= n <= 1 else n, f"{n} quadros no meio")
duck("ipc", "open", "settings", "look"); time.sleep(1.3)
do("click", 1145, Y, "sleep", 1); eq("Normais volta ao padrão", factor(), "1")
do("key", "alt-f4", "sleep", .8)
n = filmed(2.2, open_foot); eq("com animação a janela cresce aos poucos", f"{n} quadros no meio" if n >= 2 else n, f"{n} quadros no meio")
time.sleep(.5); n = filmed(1.8, close_foot); eq("e encolhe aos poucos ao fechar", f"{n} quadros no meio" if n >= 2 else n, f"{n} quadros no meio")
eq("nada de erro no efeito", sh("grep -i 'duck-windows\\|main.js' /tmp/compositor.log | grep -i error | tail -3"), "")
open_foot(); time.sleep(1.5); do("key", "meta_l-left", "sleep", .8); n = filmed(2, lambda: do("key", "meta_l-right")); eq("de uma metade da tela para a outra desliza", n >= 3 or n, True); close_foot()
end()
