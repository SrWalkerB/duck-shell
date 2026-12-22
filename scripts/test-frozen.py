#!/usr/bin/env python3
"""App que parou de responder: nada aparece sozinho; só pergunta, com a nossa janela, quando mandam fechar: scripts/test-frozen.py VM x11|wayland [PASTA DOS PRINTS]"""
import tempfile
from duck import *
OUT = Path(sys.argv[3] if len(sys.argv) > 3 else tempfile.mkdtemp())
EDITOR = "org.gnome.TextEditor"
def shot(n): duck("shot", str(OUT / f"{VM}-frozen-{n}.png"))
def invoke(n): sh(f"busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut s '{n}'")
def signal(s): sh(f"pkill -{s} -f [g]nome-text-editor")
def helper(): return sh("pgrep -fc '[k]win_killer_helper'")
def asked(): return probe().get("frozen", "")
def start(x11): # aberto e já congelado; o emulador do Android é um app X11
    signal("KILL"); time.sleep(.5); duck("app", ("--setenv=GDK_BACKEND=x11 " if x11 else "") + "gnome-text-editor --standalone"); until(lambda: any(w["app"] == EDITOR and w["active"] for w in windows()), wait=8); time.sleep(1); signal("STOP")
fresh(); duck("run")
x11 = sys.argv[2] == "x11"; kind = "X11" if x11 else "Wayland"; start(x11)
do("click", 800, 500, "sleep", .5, "click", 800, 520, "sleep", 7); eq(f"{kind}: congelado e clicado, nada aparece sozinho", (asked(), helper()), ("", "0"))
do("click", 34, 23, "sleep", .6); eq(f"{kind}: o shell continua respondendo", status()["open"], "apps"); do("key", "esc", "sleep", .4)
invoke("Window Close"); eq(f"{kind}: ao mandar fechar, pergunta com a nossa janela", until(asked, "Text Editor", 14), "Text Editor"); time.sleep(.5); shot(kind); eq(f"{kind}: a do KWin foi embora", helper(), "0")
do("key", "esc"); eq(f"{kind}: Esc espera", (until(asked, ""), any(w["app"] == EDITOR for w in windows())), ("", True))
invoke("Window Close"); until(asked, "Text Editor", 14); time.sleep(.4); do("key", "ret"); eq(f"{kind}: Enter não encerra sem querer", any(w["app"] == EDITOR for w in windows()), True)
signal("CONT"); eq(f"{kind}: se voltar a responder e fechar, a pergunta some", (until(lambda: any(w["app"] == EDITOR for w in windows()), False, 6), until(asked, "")), (False, ""))
start(x11); invoke("Window Close"); until(asked, "Text Editor", 14); time.sleep(.5); do("click", 942, 491, "sleep", .8); eq("Encerrar fecha o app", sh("pgrep -fc '[g]nome-text-editor'"), "0")
end()
