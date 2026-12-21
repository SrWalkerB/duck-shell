#!/usr/bin/env python3
"""Energia: apagar a tela, quem segura a tela ligada, senha na volta, botão de ligar e suspender: scripts/test-power.py VM [PASTA para guardar fotos] [suspend]

Com "suspend" também suspende e acorda a VM. Reinicie a VM depois: a placa de vídeo virtual perde a memória ao suspender e trava o KWin. Se a tela volta bem, só dá para ver num computador de verdade."""
from duck import *
out = next((a for a in sys.argv[2:] if a != "suspend"), "")
def choose_(**k): # escreve as escolhas e recomeça a contagem mexendo o mouse
    sh("cat > ~/.config/duck-shell/settings.json <<'X'\n" + json.dumps({"askPassword": False, "blankAfter": 0, "suspendAfter": 0, **k}) + "\nX"); time.sleep(.6); do("move", 500, 500, "move", 520, 520)
def screen(): return sh("cat /sys/class/drm/card*-*/dpms | sort -u").split("\n")[-1]
def locked(): return sh("busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver GetActive")
def hold(how, secs): sh(f"systemd-run --user --quiet --collect python3 /mnt/project/scripts/hold-awake.py {how} {secs}")
held = lambda: [(h["app"], h["screen"]) for h in probe()["held"]]
fresh(); eq("a tela começa ligada", screen(), "On")
eq("o botão de ligar é do shell", "handle-power-key" in sh("systemd-inhibit --list --no-pager"), True)

choose_(blankAfter=.05); time.sleep(4.8)
if out: duck("shot", f"{out}/escurecendo.png")
eq("escurece antes, ainda ligada", screen(), "On")
eq("apaga sozinha", until(screen, "Off", 8), "Off")
do("move", 600, 600); eq("mexer no mouse acende", until(screen, "On", 4), "On")
time.sleep(4.8); do("move", 500, 500); time.sleep(2.2); eq("mexer enquanto escurece cancela", screen(), "On")

hold("screensaver", 12); do("move", 520, 520); eq("um filme segura a tela", until(held, [("Filme", True)]), [("Filme", True)])
time.sleep(9.5); eq("e ela não apaga", screen(), "On")
eq("quando o filme fecha, volta a apagar", (until(held, [], 8), until(screen, "Off", 16)), ([], "Off"))
do("move", 500, 500); hold("portal", 5); eq("pedido pelo portal também vale", until(lambda: [h["reason"] for h in probe()["held"]], ["Chamada"]), ["Chamada"])
eq("e acaba junto com o app", until(held, [], 9), [])
hold("power", 5); eq("um download só não deixa suspender", until(held, [("Download", False)]), [("Download", False)])

choose_(blankAfter=.05, askPassword=True); eq("apaga e pede a senha", (until(screen, "Off", 16), until(locked, "b true")), ("Off", "b true"))
do("move", 600, 600); time.sleep(1.5)
if out: duck("shot", f"{out}/senha.png")
sh("sudo -n loginctl unlock-sessions"); eq("destrava", until(locked, "b false"), "b false")

choose_(powerKey="ask"); do("powerbutton", "sleep", .8); eq("botão de ligar pergunta", status()["open"], "power"); do("key", "esc", "sleep", .4)
choose_(powerKey="none"); do("powerbutton", "sleep", .8); eq("ou não faz nada", status()["open"], "")

choose_()
if "suspend" in sys.argv:
    count = lambda: int(sh("journalctl -b -k --no-pager | grep -c 'PM: suspend entry'") or 0)
    n = count(); choose_(suspendAfter=.05); time.sleep(8); do("wake"); time.sleep(3)
    eq("suspende sozinho e volta", until(count, n + 1, 8), n + 1); choose_()
    time.sleep(7); eq("sem suspender de novo em seguida", count(), n + 1)
end()
