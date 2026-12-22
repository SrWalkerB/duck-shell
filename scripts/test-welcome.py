#!/usr/bin/env python3
"""Boas-vindas: scripts/test-welcome.py VM steps|install. "install" baixa e instala de verdade o app de fotos e o de vídeos, e tira no fim."""
from duck import *
part = sys.argv[2] if len(sys.argv) > 2 else "steps"; NEXT, SKIP, ROW = (1089, 713), (1006, 713), lambda i: (800, 262 + 66 * i)
def first(): sh("systemctl --user stop duck-shell; rm -f ~/.config/duck-shell/settings*.json; systemctl --user reset-failed duck-shell; systemctl --user start duck-shell; sleep 4"); do("move", 1300, 760)
def up(): return probe().get("welcome")
def on(): return [w["title"] for w in windows() if w["app"] == "duck-welcome"]
arch = "Arch" in sh("cat /etc/os-release"); fresh()
if part == "steps":
    eq("quem já viu não vê de novo", up(), False)
    first(); eq("abre sozinha no primeiro uso", (until(up), on()), (True, ["Boas-vindas"]))
    do("click", 800, 555, "sleep", .7, "key", "ret", "sleep", .7, "click", 725, 310, "sleep", .8); eq("escolher o tema escuro vale na hora", until(lambda: cfg("dark")), True); do("click", 560, 310, "sleep", .8)
    do("key", "ret", "sleep", .7, "click", 1078, 261, "sleep", .6); eq("dock com nomes", until(lambda: cfg("dockNames")), True)
    m = probe()["missing"]; do("key", "ret", "sleep", .7); eq("nada vem marcado: continuar não instala", (do("key", "ret", "sleep", .7) if m else None, probe()["installing"], status()["asking"]), (None, [], False))
    duck("shot", "/tmp/duck-tips.png"); eq("ainda não terminou", bool(cfg("welcomed")), False); do("key", "ret", "sleep", .8); eq("começar a usar fecha e guarda", (up(), cfg("welcomed")), (False, True))
    sh("systemctl --user restart duck-shell; sleep 4.5"); eq("não volta na próxima entrada", up(), False)
    do("key", "meta_l-spc", "sleep", .7, "text", "boas", "sleep", .7, "key", "ret", "sleep", 1); do("click", 1232, 270, "sleep", 1); duck("ipc", "open", "welcome", "''"); eq("dá para abrir de novo, uma janela só", on(), ["Boas-vindas"]); duck("ipc", "open", "settings", "system"); time.sleep(1); eq("convive com as Configurações", sorted({w["app"] for w in windows()}), ["duck-settings", "duck-welcome"])
    first(); until(up); do("click", 1138, 115, "sleep", .8); eq("fechar no X também conta como visto", (up(), cfg("welcomed")), (False, True))
    first(); until(up); do("click", 800, 555, "sleep", .7, "click", *SKIP, "sleep", .8); eq("pular também", (up(), cfg("welcomed")), (False, True))
else:
    have = sh("for p in loupe showtime gst-libav; do " + ("pacman -Q" if arch else "rpm -q") + " $p >/dev/null 2>&1 && echo $p; done")
    if have: sys.exit("Já instalado, não mexo: " + have)
    m = probe()["missing"]; eq("percebe o que falta", m[-2:], ["photos", "video"]); at = lambda k: ROW(m.index(k))
    first(); until(up); do("key", "ret", "sleep", .6, "key", "ret", "sleep", .6, "key", "ret", "sleep", .6, "key", "ret", "sleep", .8, "click", *at("photos"), "sleep", .4, "click", *NEXT, "sleep", .5)
    eq("instalar pede a senha", until(lambda: status()["asking"], wait=8), True); do("key", "esc"); eq("cancelar diz que nada foi instalado", until(lambda: "cancelou" in probe()["installError"], wait=6), True)
    if arch: # a rede existe, mas nada responde; os pacotes de um teste anterior não podem estar guardados
        sh("sudo -n sh -c 'rm -f /var/cache/pacman/pkg/loupe-* /var/cache/pacman/pkg/showtime-*'")
        sh("sudo -n nft add table inet cut; sudo -n nft 'add chain inet cut o { type filter hook output priority 0; }'; sudo -n nft add rule inet cut o tcp dport '{80,443}' reject; sudo -n nft add rule inet cut o udp dport 53 reject")
        do("click", *NEXT); until(lambda: status()["asking"], wait=8); do("text", "dev", "key", "ret")
    else: sh("sudo -n systemd-run --quiet sh -c 'nmcli networking off; sleep 7; nmcli networking on'"); time.sleep(1.5); do("click", *NEXT); time.sleep(9) # sem rede nenhuma: nem pede a senha
    eq("sem internet, explica", until(lambda: "Sem internet" in probe().get("installError", ""), wait=25), True); sh("sudo -n nft delete table inet cut 2>/dev/null; true")
    do("click", *at("video"), "sleep", .4, "click", *NEXT); until(lambda: status()["asking"], wait=8); do("text", "dev", "key", "ret"); eq("instala os dois", until(lambda: probe()["installing"], ["photos", "video"], 5), ["photos", "video"]); time.sleep(2.5); duck("shot", "/tmp/duck-installing.png")
    sh("systemctl --user restart duck-shell; sleep 3"); eq("o shell reinicia no meio e a instalação segue", until(lambda: probe()["missing"], m[:-2], 45), m[:-2]); duck("shot", "/tmp/duck-installed.png")
    if not until(lambda: not sh("pgrep -x 'dnf|dnf5|pacman'"), wait=20): print("ainda instalando")
    print(sh("sudo -n " + ("pacman -Rns --noconfirm loupe showtime gst-libav" if arch else "dnf remove -y loupe showtime") + " 2>&1 | tail -2"))
sh("echo '{\"welcomed\": true}' > ~/.config/duck-shell/settings.json; systemctl --user restart duck-shell")
end()
