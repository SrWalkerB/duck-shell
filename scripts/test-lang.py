#!/usr/bin/env python3
"""Idioma: scripts/test-lang.py VM shell|apps. "shell" troca e confere cada parte; "apps" instala as regras do espanhol, sai, entra e confere se os outros programas mudaram; desfaz no fim."""
from duck import *
part = sys.argv[2] if len(sys.argv) > 2 else "shell"; arch = "Arch" in sh("cat /etc/os-release")
def use(l): # como a pessoa: pela página Idioma
    duck("ipc", "open", "settings", "lang"); until(lambda: status().get("settings"), "lang"); time.sleep(1.4); do("click", 930, 210, "sleep", .2, "key", "ctrl-a", "text", l, "sleep", .5, "key", "ret", "sleep", 1.4)
def title(): return next((w["title"] for w in windows() if w["app"] == "duck-settings"), "")
def lock(): return sh("cat ~/.local/share/plasma/shells/duck.shell/contents/lockscreen/LockScreen.qml").split("root.checking ? ")[1].split('"')[3]
def tab(): return sh("grep -o 'text: \"[^\"]*\"' ~/.local/share/kwin/tabbox/duck-*/contents/ui/main.qml").split('"')[1::2]
def app(): return sh("systemctl --user show-environment | grep -E '^LANG(UAGE)?=' | sort | paste -sd' '")
base = app(); english = "en_" in base; fresh()
if part == "shell":
    eq("começa em português", (use("brasil"), title(), lock(), tab()), (None, "Configurações", "Senha", ["Nenhuma janela aberta"]))
    use("states"); eq("inglês na janela, no bloqueio e no Alt + Tab", (title(), lock(), tab()), ("Settings", "Password", ["No open windows"])); duck("shot", "/tmp/duck-en.png")
    eq("os teclados também", [l["name"] for l in status()["layouts"]], ["English (US, alt. intl.)", "Portuguese (Brazil)"])
    do("key", "meta_l-spc", "sleep", .8, "text", "shortc", "sleep", .8, "key", "ret", "sleep", .9); eq("a busca acha pelo nome em inglês", status()["settings"], "keys"); duck("shot", "/tmp/duck-en2.png")
    duck("ipc", "close"); do("right", 1350, 700, "sleep", .6); eq("o menu da área de trabalho", probe()["menu"][0], "New folder"); do("key", "esc", "sleep", .3)
    use("mex"); eq("espanhol", (title(), lock(), tab()), ("Configuración", "Contraseña", ["No hay ventanas abiertas"])); duck("shot", "/tmp/duck-es.png")
    sh("systemctl --user restart duck-shell; sleep 3"); duck("ipc", "open", "settings", "look"); time.sleep(1); eq("continua depois de reiniciar", title(), "Configuración")
    sh("sed -i 's/\"es_MX\"/\"xx\"/' ~/.config/duck-shell/settings.json; sleep 1.5"); eq("um valor estragado volta ao do sistema", (cfg("language"), title()), ("", "Settings" if english else "Configurações"))
    sh("echo '{\"welcomed\": true}' > ~/.config/duck-shell/settings.json; systemctl --user restart duck-shell; sleep 3"); eq("quem já usava em português continua nele", cfg("language"), "pt_BR")
else:
    has = lambda: "es_ES" in sh("locale -a")
    if has(): sys.exit("O espanhol já está instalado, não mexo")
    use("espana"); duck("shot", "/tmp/duck-learn.png"); do("click", 1221, 386); eq("instalar pede a senha", until(lambda: status()["asking"], wait=8), True)
    do("text", "dev", "key", "ret"); eq("o sistema aprende o idioma", until(has, wait=45), True); time.sleep(1.5); duck("shot", "/tmp/duck-learned.png")
    sh("sudo -n systemctl restart getty@tty1"); time.sleep(9); eq("na próxima entrada os apps abrem em espanhol", until(app, "LANG=es_ES.UTF-8 LANGUAGE=es_ES:es", 15), "LANG=es_ES.UTF-8 LANGUAGE=es_ES:es")
    duck("app", "gnome-calculator"); eq("a calculadora", until(lambda: [w["title"] for w in windows() if "alculator" in w["app"]], ["Calculadora"], 8), ["Calculadora"]); duck("shot", "/tmp/duck-app-es.png")
    print(sh("sudo -n " + ("sh -c \"sed -i 's/^es_ES.UTF-8 UTF-8/#&/' /etc/locale.gen; locale-gen; pacman -Q firefox-i18n-es-es && pacman -Rns --noconfirm firefox-i18n-es-es\"" if arch else "dnf remove -y glibc-langpack-es") + " 2>&1 | tail -1"))
    fresh(); sh("sudo -n systemctl restart getty@tty1"); time.sleep(9); eq("de volta ao português, tudo como antes", until(app, base, 10), base)
fresh(); end()
