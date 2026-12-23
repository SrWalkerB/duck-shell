#!/usr/bin/env python3
"""O que não pode acontecer com a pessoa: scripts/test-safety.py VM trust|text|copy|leave|lock [PASTA para guardar fotos]

trust: atalho desconhecido não roda sem perguntar. text: HTML no título de uma janela ou num aviso não busca nada na internet.
copy: datas, andamento, parar e nada pela metade. leave: desligar espera quem tem algo por salvar; no fim sai da sessão. lock: sem o shell, a tela ainda bloqueia."""
from duck import *
part = sys.argv[2]; out = sys.argv[3] if len(sys.argv) > 3 else ""
def shot(n): out and duck("shot", f"{out}/{n}-{VM}.png")
def at(k): c = probe()["cells"][k]; return 14 + c[0] * 108 + 54, 58 + c[1] * 108 + 34
fresh()
if part == "trust":
    def put(n, run): sh(f"printf '[Desktop Entry]\\nType=Application\\nName=Fatura\\n{run}\\n' > ~/Desktop/{n}"); until(lambda: n in probe()["cells"])
    ran = lambda: sh("cat /tmp/rodou 2>/dev/null | wc -l"); sh("rm -f /tmp/rodou ~/.config/duck-shell/trusted")
    put("fatura.desktop", 'Exec=sh -c "echo a >> /tmp/rodou"'); do("double", *at("fatura.desktop"), "sleep", .8); shot("trust")
    eq("atalho novo pergunta e mostra o comando", (probe()["doubts"], ran()), (['sh -c "echo a >> /tmp/rodou"'], "0"))
    do("key", "esc", "sleep", .8); eq("Esc não abre", (probe()["doubts"], ran()), ([], "0"))
    do("double", *at("fatura.desktop"), "sleep", .8, "click", 953, 516); eq("confiar abre", (until(ran, "1"), probe()["doubts"]), ("1", []))
    do("double", *at("fatura.desktop")); eq("depois não pergunta mais", (until(ran, "2"), probe()["doubts"]), ("2", []))
    put("fatura.desktop", 'Exec=sh -c "echo b >> /tmp/rodou"'); do("double", *at("fatura.desktop"), "sleep", .8); eq("se o conteúdo muda, pergunta de novo", (len(probe()["doubts"]), ran()), (1, "2")); do("key", "esc", "sleep", .5)
    put("dois.desktop", 'Exec=true\\nExec=sh /tmp/escondido'); do("double", *at("dois.desktop"), "sleep", .8); eq("comando repetido aparece também", probe()["doubts"], ["true\nsh /tmp/escondido"]); do("key", "esc", "sleep", .5)
    sh("ln -s /usr/share/applications/foot.desktop ~/Desktop/foot.desktop"); until(lambda: "foot.desktop" in probe()["cells"]); do("double", *at("foot.desktop")); eq("atalho do sistema abre direto", until(lambda: [w["app"] for w in windows()], ["foot"], 6), ["foot"]); sh("pkill -x foot")
if part == "text":
    img = lambda n: f'<img src="http://127.0.0.1:8099/{n}.png">'
    sh("pkill -f '[h]ttp.server 8099'"); sh("rm -f /tmp/pedidos; cd /tmp; setsid python3 -m http.server 8099 >/dev/null 2>/tmp/pedidos </dev/null & sleep 1"); asked = lambda: sh("grep -o 'GET [^ ]*' /tmp/pedidos | sort -u | paste -sd' '")
    sh("cat > /tmp/janela.sh <<'X'\nexec foot -T 'Oi " + img("titulo") + " <b>pato</b>' sleep 60\nX\nsetsid sh /tmp/janela.sh >/dev/null 2>&1 </dev/null &"); until(lambda: len(windows()), 1)
    x = next(d[1:] for d in json.loads(duck("ipc", "probe"))["dock"] if d[1] == "foot")[1]; do("move", x, 845, "sleep", 1.2); shot("title")
    sh("cat > /tmp/aviso.sh <<'X'\nnotify-send 'Oi " + img("resumo") + "' 'corpo <b>forte</b> " + img("corpo") + " fim'\nX\nsh /tmp/aviso.sh"); time.sleep(1.2); shot("notice")
    eq("nada foi buscado na internet", asked(), ""); sh("curl -s -o /dev/null http://127.0.0.1:8099/prova"); eq("e o teste sabe ver um pedido", asked(), "GET /prova"); sh("pkill -x foot; pkill -f '[h]ttp.server 8099'")
if part == "copy":
    stamp = lambda d: sh(f"cd {d} && find . | sort | xargs -d '\\n' stat -c '%n %a %Y' | grep -v '^\\. '"); hidden = lambda d: sh(f"ls -A {d} | grep -c '^.duck-'")
    make = "mkdir -p {0}/album/viagem; echo oi > {0}/album/viagem/a.txt; echo tchau > {0}/album/b.sh; chmod 750 {0}/album/b.sh; chmod 555 {0}/album/viagem; ln -s b.sh {0}/album/atalho; touch -h -d 2019-05-04 {0}/album/viagem/a.txt {0}/album/b.sh {0}/album/atalho {0}/album/viagem {0}/album"
    sh("chmod -R u+w /tmp/origem ~/Desktop ~/Documents/copia 2>/dev/null; rm -rf /tmp/origem ~/Documents/copia; mkdir -p /tmp/origem ~/Desktop/caixa"); sh(make.format("/tmp/origem")); was = stamp("/tmp/origem")
    def paste(cut, a, to): duck("ipc", "put", a, to, str(cut).lower()); time.sleep(.3)
    paste(False, "/tmp/origem/album", "/home/dev/Desktop"); until(lambda: sh("ls ~/Desktop/album"), "atalho b.sh viagem".replace(" ", "\n")); eq("copiar guarda datas e permissões", [l for l in stamp("~/Desktop").split("\n") if "album" in l], was.split("\n"))
    paste(True, "/tmp/origem/album", "/home/dev/Desktop"); eq("mover com nome repetido não troca nada", (until(lambda: "Já existe" in probe()["said"]), sh("ls ~/Desktop | paste -sd' '")), (True, "album caixa"))
    paste(True, "/tmp/origem/album", "/home/dev/Desktop/caixa"); eq("origem que não deixa apagar: diz, e nada se perde", (until(lambda: "não deu para apagar o original" in probe()["said"]), stamp("~/Desktop/caixa"), sh("cat /tmp/origem/album/viagem/a.txt")), (True, was, "oi"))
    sh("chmod -R u+w /tmp/origem ~/Desktop/caixa; rm -rf /tmp/origem/album ~/Desktop/caixa/*"); sh(make.format("/tmp/origem").replace("chmod 555", "chmod 755")); was = stamp("/tmp/origem")
    paste(True, "/tmp/origem/album", "/home/dev/Desktop/caixa"); eq("mover para outro disco leva tudo e apaga a origem", (until(lambda: sh("ls /tmp/origem | wc -l"), "0"), stamp("~/Desktop/caixa")), ("0", was))
    # Pendrive lento: 8 MB por segundo
    run("scripts/usb.py", VM, "pull", "LENTO"); (ROOT / f"vm/usb/{VM}-LENTO.img").unlink(missing_ok=True) # novo a cada vez: arrancado sem ejetar, o exFAT perde espaço
    run("scripts/usb.py", VM, "plug", "LENTO", "exfat", "256", "8"); G = "/run/media/dev/LENTO"; until(lambda: sh(f"test -d {G} && echo sim"), "sim", 10); sh(f"rm -rf {G}/* {G}/.duck-*; head -c 120000000 /dev/urandom > ~/Desktop/filme.bin; touch -d 2020-02-02 ~/Desktop/filme.bin"); time.sleep(.5)
    paste(False, "/home/dev/Desktop/filme.bin", G); j = until(lambda: len(probe()["jobs"]), 1, 6) and probe()["jobs"]; time.sleep(2); k = probe()["jobs"]; shot("copy")
    eq("a cópia longa mostra o andamento", (j[0]["name"], j[0]["total"], 0 < j[0]["done"] <= k[0]["done"] < j[0]["total"]), ("filme.bin", 120000000, True)); eq("pela metade não aparece com o nome certo", (sh(f"ls {G}"), hidden(G)), ("", "1"))
    do("click", 1554, 706); eq("parar no × limpa tudo", (until(lambda: probe()["jobs"], [], 8), hidden(G), sh(f"ls {G}"), sh("ls ~/Desktop/filme.bin")), ([], "0", "", "/home/dev/Desktop/filme.bin"))
    t = time.time(); paste(True, "/home/dev/Desktop/filme.bin", G); until(lambda: len(probe()["jobs"]), 1, 6); until(lambda: probe()["jobs"], [], 40); eq("mover para o pendrive termina, com a data", (sh(f"stat -c '%s %y' {G}/filme.bin | cut -c1-20"), sh("ls ~/Desktop | grep -c filme")), ("120000000 2020-02-02", "0")); print(f"      em {time.time() - t:.0f} s")
    sh("head -c 200000000 /dev/urandom > ~/Desktop/grande.bin"); time.sleep(.5); paste(False, "/home/dev/Desktop/grande.bin", G); eq("sem espaço: diz e não deixa sobra", (until(lambda: probe()["said"], 'Não há espaço para "grande.bin".', 40), hidden(G)), ('Não há espaço para "grande.bin".', "0"))
    run("scripts/usb.py", VM, "pull", "LENTO"); sh("chmod -R u+w ~/Desktop /tmp/origem; rm -rf ~/Desktop/* /tmp/origem")
if part == "leave":
    up = lambda: sh("cat /proc/sys/kernel/random/boot_id; pgrep -x kwin_wayland"); was = up(); held = lambda: [(u.get("app"), u.get("reason")) for u in probe()["unsaved"]]
    sh("systemd-run --user --quiet --collect python3 /mnt/project/scripts/hold-awake.py unsaved 25"); eq("o shell sabe quem tem algo por salvar", until(lambda: [r for _, r in held()], ["Texto sem salvar"]), ["Texto sem salvar"]); eq("e isso não segura a suspensão", probe()["held"], [])
    duck("ipc", "act", "power"); time.sleep(.6); do("key", "ret", "sleep", 1); shot("leave"); eq("Desligar pergunta em vez de desligar", (probe()["leaving"], up()), ("poweroff", was))
    do("key", "esc", "sleep", .6); eq("Esc volta", probe()["leaving"], ""); until(held, [], 30)
    sh("systemd-run --user --scope --quiet --collect --slice=app.slice --unit=app-duck-org.gnome.TextEditor-1.scope gnome-text-editor --new-window >/dev/null 2>&1 &"); until(lambda: len(windows()), 1, 8); time.sleep(1.5); do("text", "quack", "sleep", 1.5); print("      Editor de Texto com texto por salvar:", held())
    duck("ipc", "act", "power"); time.sleep(.6); do("key", "ret", "sleep", 1); shot("leave-editor"); eq("o Editor de Texto também é respeitado", (probe()["leaving"], up()), ("poweroff", was)); do("key", "esc", "sleep", .6); sh("pkill -f [g]nome-text-editor; rm -rf ~/.local/share/org.gnome.TextEditor"); until(held, [], 6)
    sh("sh ~/.local/share/duck-run.sh ok")
    duck("ipc", "act", "power"); time.sleep(.6); do("key", "left", "key", "left", "key", "ret"); eq("sem nada por salvar, sai na hora", until(lambda: up() != was, wait=15), True); time.sleep(5); eq("e a sessão volta", until(lambda: duck("ipc", "probe").startswith("{"), wait=20), True); eq("sair não deixa o KWin contando", sh("kreadconfig6 --file kscreenlockerrc --group Daemon --key Autolock"), "false")
if part == "lock":
    rule = lambda: sh("kreadconfig6 --file kscreenlockerrc --group Daemon --key Autolock; kreadconfig6 --file kscreenlockerrc --group Daemon --key Timeout").split("\n"); locked = lambda: sh("busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver GetActive")
    sh("""echo '{"welcomed": true, "blankAfter": 3}' > ~/.config/duck-shell/settings.json"""); time.sleep(1); eq("com o shell de pé, o KWin não conta", rule()[0], "false")
    sh("pkill -SEGV -x quickshell"); eq("o shell caiu: o KWin assume", until(rule, ["true", "4"], 6), ["true", "4"])
    sh("systemctl --user stop duck-shell; kwriteconfig6 --file kscreenlockerrc --group Daemon --key Timeout 1; busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.kde.screensaver configure"); do("move", 600, 600); eq("sem o shell, a tela bloqueia sozinha", (locked(), until(locked, "b true", 80)), ("b false", "b true"))
    sh("sudo -n loginctl unlock-sessions; systemctl --user start duck-shell"); time.sleep(3); sh("sh ~/.local/share/duck-run.sh ok"); eq("com o shell firme, o KWin larga", rule()[0], "false")
    sh("""echo '{"welcomed": true, "askPassword": false}' > ~/.config/duck-shell/settings.json"""); time.sleep(1); sh("pkill -SEGV -x quickshell"); time.sleep(3); eq("quem não quer senha continua sem", rule()[0], "false"); sh("rm -f $XDG_RUNTIME_DIR/duck-falls* $XDG_RUNTIME_DIR/duck-back")
end()
