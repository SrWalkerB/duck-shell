#!/usr/bin/env python3
"""Terminal: sem nenhum instalado, atalho, pasta, escolha e programa de texto: scripts/test-term.py VM. Tira e põe o foot e o ptyxis na VM."""
from duck import *
def apps(): return sorted({w["app"] for w in windows()})
def cwd(): return sh("readlink /proc/$(pgrep -n -x bash -t $(ls -t /dev/pts | grep -v ptmx | head -1 | sed s,^,pts/,))/cwd")
def close(): sh("pkill -x foot; pkill -x ptyxis; pkill -f [p]tyxis-agent; true"); until(apps, [])
arch = "Arch" in sh("cat /etc/os-release")
fresh(); sh("pkill -x ptyxis; sudo -n " + ("pacman -Rdd --noconfirm foot ptyxis" if arch else "rpm -e --nodeps foot ptyxis") + " 2>&1 | tail -1; for p in foot ptyxis; do command -v $p && sudo -n " + ("pacman -Rdd --noconfirm" if arch else "rpm -e --nodeps") + " $p; done; true"); time.sleep(1.5)
do("key", "meta_l-ret"); eq("sem terminal, pergunta antes", (until(lambda: probe()["noTerminal"]), probe()["terminals"]), (True, []))
do("key", "esc", "sleep", .4); eq("Esc não instala nada", (probe()["noTerminal"], sh("command -v ptyxis")), (False, ""))
do("key", "meta_l-ret", "sleep", .7, "click", 946, 492, "sleep", .3); eq("pede a senha", until(lambda: status()["asking"], wait=8), True)
do("text", "dev", "key", "ret"); eq("instala e já abre", until(apps, ["org.gnome.Ptyxis"], 45), ["org.gnome.Ptyxis"])
close(); sh("sudo -n " + ("pacman -S --noconfirm foot" if arch else "dnf install -y -q foot") + " >/dev/null 2>&1"); eq("aparece na escolha sem reiniciar", until(lambda: probe()["terminals"], ["foot", "org.gnome.Ptyxis"], 8), ["foot", "org.gnome.Ptyxis"])
sh("mkdir -p ~/Desktop/'Minha pasta'"); time.sleep(1)
for name, app in (("foot", "foot"), ("org.gnome.Ptyxis", "org.gnome.Ptyxis")):
    duck("ipc", "open", "settings", "apps"); time.sleep(1.2); do("click", 1182, 215, "sleep", .5, "click", 1182, 268 if app == "foot" else 304, "sleep", .5); eq(f"escolher {app} nas Configurações", until(lambda: cfg("terminal"), name), name); do("click", 1264, 89, "sleep", .5)
    do("key", "meta_l-ret"); eq(f"{app}: Super + Enter", (until(apps, [app], 6), until(cwd, "/home/dev")), ([app], "/home/dev"))
    c = probe()["cells"]["Minha pasta"]; do("right", 14 + c[0] * 108 + 54, 58 + c[1] * 108 + 34, "sleep", .5); choose("Abrir no terminal"); eq(f"{app}: abre na pasta", until(cwd, "/home/dev/Desktop/Minha pasta", 6), "/home/dev/Desktop/Minha pasta"); close()
    do("key", "meta_l-spc", "sleep", .7, "text", "htop", "sleep", .7, "key", "ret"); eq(f"{app}: programa de texto roda dentro dele", (until(apps, [app], 6), until(lambda: sh("pgrep -c -x htop"), "1")), ([app], "1")); sh("pkill -x htop"); close()
sh("echo '{ \"welcomed\": true, \"language\": \"pt_BR\", \"pinned\": [\"org.gnome.Calculator\",\"org.gnome.Ptyxis\",\"duck-settings\"] }' > ~/.config/duck-shell/settings.json; systemctl --user restart duck-shell; sleep 2.5"); p = probe(); eq("dock começa com os favoritos, e o terminal vem dela", ([d[1] for d in p["dock"]], p["terminal"]), (["org.gnome.Calculator", "org.gnome.Ptyxis", "duck-settings"], "org.gnome.Ptyxis"))
end()
