#!/usr/bin/env python3
"""Pendrive: aviso, ícone, copiar, ejetar, em uso, arrancado, com a tela bloqueada e com senha: scripts/test-usb.py VM [basic|hard|slow|secret]

Usa os pendrives de mentira de scripts/usb.py. "secret" precisa de vm/usb/VM-COFRE.img, um disco LUKS com a senha pato123."""
from duck import *
part = sys.argv[2] if len(sys.argv) > 2 else "all"
def usb(*a): return run("scripts/usb.py", VM, *a)
def disks(): return [(d["name"], bool(d["path"])) for d in probe()["disks"]]
def notes(): return status()["notices"]
def cell(): c = next((v for k, v in probe()["cells"].items() if k.startswith(":disk-")), None); return c and (14 + c[0] * 108 + 54, 58 + c[1] * 108 + 34)
def clean(): duck("sh", "sudo -n loginctl unlock-sessions; pkill -f [n]autilus"); [usb("pull", n) for n in ("PATO", "COFRE", "GANSO")]; until(disks, [], 6)
def plug(n="PATO"): usb("plug", n)
clean(); fresh(); sh(f"rm -rf ~/Desktop/*; echo quack > ~/Desktop/nota.txt; mkdir -p ~/Desktop/fotos/viagem; head -c 3000000 /dev/urandom > ~/Desktop/fotos/viagem/a.jpg"); time.sleep(.6)
on = [("PATO", True)]; P = "/run/media/dev/PATO"
if part in ("all", "basic"):
    plug(); eq("fica pronto sozinho", until(disks, on, 10), on); eq("avisa", until(notes, ["PATO está pronto"]), ["PATO está pronto"]); sh(f"rm -rf {P}/*")
    c = until(lambda: cell() is not None) and cell(); eq("aparece na área de trabalho", c is not None, True)
    do("click", 1268, 164, "sleep", 2.5); eq("Abrir no aviso abre a pasta", until(lambda: [w["title"] for w in windows()], ["PATO"], 6), ["PATO"]); do("key", "alt-f4", "sleep", .8)
    a, b = [(14 + v[0] * 108 + 54, 58 + v[1] * 108 + 34) for v in (probe()["cells"]["nota.txt"], probe()["cells"]["fotos"])]
    do("drag", *a, *c, "sleep", .5); do("drag", *b, *c); eq("arrastar para ele copia, e o original fica", (until(lambda: sh(f"cat {P}/nota.txt; cmp {P}/fotos/viagem/a.jpg ~/Desktop/fotos/viagem/a.jpg && echo igual"), "quack\nigual"), sh("ls ~/Desktop | paste -sd' '")), ("quack\nigual", "fotos nota.txt"))
    sh("systemctl --user restart duck-shell; sleep 3"); eq("reiniciar o shell não avisa de novo", (disks(), notes()), (on, []))
    do("right", *cell(), "sleep", .4); choose("Ejetar"); eq("ejetar solta e avisa que pode tirar", (until(disks, [], 10), until(notes, ["Pode tirar PATO"]), sh("ls /run/media/dev | wc -l")), ([], ["Pode tirar PATO"], "0"))
    img = ROOT / f"vm/usb/{VM}-PATO.img"; eq("tudo ficou gravado", subprocess.run(["mtype", "-i", img, "::nota.txt"], capture_output=True, text=True).stdout.strip(), "quack")
    usb("pull"); time.sleep(1); eq("tirar depois não reclama", notes(), ["Pode tirar PATO"])
if part in ("all", "hard"):
    plug(); until(disks, on, 10); sh(f"(cd {P} && exec systemd-run --user --quiet --collect --working-directory={P} sleep 300)"); time.sleep(.5); do("right", *cell(), "sleep", .4); choose("Ejetar")
    eq("em uso: não solta e diz quem usa", (until(notes, ["PATO ainda está em uso"], 6), disks()), (["PATO ainda está em uso"], on)); duck("shot", f"shots/usb-busy-{VM}.png")
    sh("pkill -x sleep"); do("click", 1296, 164); eq("Tentar de novo funciona", (until(disks, [], 8), until(notes, ["Pode tirar PATO"])), ([], ["Pode tirar PATO"])); usb("pull"); time.sleep(.5)
    plug(); until(disks, on, 10); usb("pull"); eq("arrancado: some e avisa", (until(disks, [], 8), until(lambda: "PATO saiu sem ejetar" in notes()), sh("ls /run/media/dev | wc -l")), ([], True, "0"))
    sh("sudo -n loginctl lock-sessions"); lock = "busctl --user call org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver GetActive"; until(lambda: sh(lock), "b true"); plug(); time.sleep(4); eq("tela bloqueada: não abre nada", (sh(lock), sh("ls /run/media/dev | wc -l")), ("b true", "0")); sh("sudo -n loginctl unlock-sessions"); eq("ao desbloquear, fica pronto", until(disks, on, 8), on)
if part in ("all", "slow"):
    usb("plug", "GANSO", "exfat", "256", "8"); eq("exFAT também abre", until(disks, [("GANSO", True)], 10), [("GANSO", True)]); G = "/run/media/dev/GANSO"; sh(f"rm -f {G}/*; head -c 80000000 /dev/urandom > ~/Desktop/filme.bin; cp ~/Desktop/filme.bin {G}/"); t = time.time()
    do("right", *cell(), "sleep", .4); choose("Ejetar"); eq("gravando: avisa para não tirar", (until(lambda: probe()["said"], "Terminando de gravar. Não tire ainda", 3), [d["busy"] for d in probe()["disks"]]), ("Terminando de gravar. Não tire ainda", [True])); time.sleep(.5); duck("shot", f"shots/usb-slow-{VM}.png")
    eq("só diz que pode tirar no fim", (until(disks, [], 25), until(notes, ["Pode tirar GANSO"])), ([], ["Pode tirar GANSO"])); print(f"      em {time.time() - t:.0f} s")
    usb("pull", "GANSO"); plug("GANSO"); until(disks, [("GANSO", True)], 10); eq("o arquivo chegou inteiro", sh(f"cmp {G}/filme.bin ~/Desktop/filme.bin && echo igual"), "igual")
if part in ("all", "secret"):
    plug("COFRE"); eq("protegido: aparece fechado", until(lambda: [d["locked"] for d in probe()["disks"]], [True], 10), [True]); do("double", *(until(lambda: cell() is not None) and cell()), "sleep", .8); eq("abrir pede a senha", probe()["asking"] != "", True); duck("shot", f"shots/usb-secret-{VM}.png")
    do("text", "errada", "key", "ret", "sleep", 2.5); eq("senha errada continua pedindo", (probe()["asking"] != "", [d["locked"] for d in probe()["disks"]]), (True, [True]))
    do("text", "pato123", "key", "ret"); eq("senha certa abre a pasta", (until(disks, [("COFRE", True)], 8), until(lambda: [w["title"] for w in windows()], ["COFRE"], 8), probe()["asking"]), ([("COFRE", True)], ["COFRE"], "")); do("key", "alt-f4", "sleep", .8)
    do("right", *cell(), "sleep", .4); choose("Ejetar"); eq("ejetar também tranca", (until(disks, [], 10), sh("ls /dev/mapper | grep -c luks")), ([], "0"))
clean(); sh("rm -rf ~/Desktop/*"); end()
