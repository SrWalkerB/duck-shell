#!/usr/bin/env python3
"""Fluidez: quadros perdidos em cada animação, pelo registro do próprio KWin: scripts/test-fluid.py VM [PARTE...]
Liga o registro (KWIN_LOG_PERFORMANCE_DATA) e entra de novo na sessão; "off" como parte desliga. VAR=valor põe uma variável no KWin. Mede o que a VM desenha, não o que a janela dela mostra no PC."""
import socket
from duck import *
args = [a for a in sys.argv[2:] if "=" not in a]; env = [a for a in sys.argv[2:] if "=" in a]
FLAG = "~/.duck-perf"
def relogin():
    sh("sudo -n systemctl restart getty@tty1; sleep 1"); until(lambda: '"dock"' in duck("ipc", "probe"), wait=25); time.sleep(3)
def setup(on):
    sh(r"sed -i '/duck-perf/d' ~/.bash_profile; rm -f ~/kwin\ perf*.csv " + FLAG)
    if on: sh(f"printf 'export KWIN_LOG_PERFORMANCE_DATA=1 {' '.join(env)}\\n' > {FLAG}; sed -i '1i . {FLAG} # duck-perf' ~/.bash_profile")
    relogin()
class Hand: # mouse e teclado sem abrir um programa por gesto, para o movimento ser contínuo
    def __init__(h):
        h.s = socket.socket(socket.AF_UNIX); h.s.connect(str(ROOT / "vm" / VM / "qmp.sock")); h.f = h.s.makefile("rw"); h.f.readline(); h.cmd("qmp_capabilities")
    def cmd(h, name, **a):
        h.f.write(json.dumps({"execute": name, "arguments": a}) + "\n"); h.f.flush()
        while not {"return", "error"} & json.loads(h.f.readline()).keys(): pass
    def ev(h, *e): h.cmd("input-send-event", events=list(e))
    def move(h, x, y): h.ev(*({"type": "abs", "data": {"axis": k, "value": int(v)}} for k, v in (("x", x * 32767 / 1600), ("y", y * 32767 / 900))))
    def btn(h, down, b="left"): h.ev({"type": "btn", "data": {"down": down, "button": b}})
    def click(h, x, y): h.move(x, y); time.sleep(.05); h.btn(True); time.sleep(.04); h.btn(False)
    def key(h, *k): h.cmd("send-key", keys=[{"type": "qcode", "data": i} for i in k])
    def glide(h, x, y, x2, y2, secs): # 125 passos por segundo, como um mouse comum
        n = int(secs * 125); t = time.perf_counter()
        for i in range(n + 1): h.move(x + (x2 - x) * i / n, y + (y2 - y) * i / n); time.sleep(max(0, t + (i + 1) * .008 - time.perf_counter()))
    def close(h): h.s.close()
marks = []
def part(name, act, secs=.6):
    a = time.monotonic(); act(); time.sleep(secs); marks.append((name, a, time.monotonic()))
if args == ["off"]: setup(False); print("registro desligado"); sys.exit()
fresh(); setup(True)
off = float(sh("python3 -c 'import time; print(time.monotonic())'")); off -= time.monotonic() - .02
h = Hand(); h.move(1000, 650); time.sleep(.5)
want = lambda k: not args or k in args
if want("shell"):
    for _ in range(3):
        part("busca abre", lambda: h.key("meta_l", "spc")); part("busca fecha", lambda: h.key("esc"), .5)
        part("painel rápido abre", lambda: h.click(1512, 23)); part("painel rápido fecha", lambda: h.key("esc"), .5)
        part("calendário abre", lambda: h.click(800, 23)); part("calendário fecha", lambda: h.key("esc"), .5)
        part("apps abre", lambda: h.click(34, 23)); part("apps fecha", lambda: h.key("esc"), .5)
        h.move(530, 845); time.sleep(.4); part("mouse pela dock", lambda: h.glide(530, 845, 1010, 845, 1.2), .2); h.move(1000, 650); time.sleep(.4)
if want("windows"):
    duck("app", "gnome-calculator", "foot"); time.sleep(3)
    for _ in range(3):
        part("minimiza", lambda: h.key("meta_l", "down")); part("volta", lambda: h.click(744, 840)); h.move(1000, 650)
        part("maximiza", lambda: h.key("meta_l", "pgup")); part("volta ao tamanho", lambda: h.key("meta_l", "pgup"))
        part("encaixa à esquerda", lambda: h.key("meta_l", "left")); part("de metade em metade", lambda: h.key("meta_l", "right")); part("solta", lambda: h.key("meta_l", "backspace"))
        part("troca de área", lambda: h.click(113, 23)); part("volta de área", lambda: h.click(75, 23))
        part("fecha janela", lambda: h.key("alt", "f4")); duck("app", "foot"); time.sleep(1)
        part("abre janela", lambda: duck("app", "foot"), .8); h.key("alt", "f4"); time.sleep(.5)
    w = 171
    h.move(700, w); time.sleep(.1); h.btn(True); part("arrasta janela", lambda: (h.glide(700, w, 1000, 400, .8), h.glide(1000, 400, 500, 300, .8), h.glide(500, 300, 700, w, .6)), .1); h.btn(False)
if want("settings"):
    duck("ipc", "open", "settings", "look"); time.sleep(1.5); h.move(1100, 500)
    def roll(d):
        for _ in range(14): h.btn(True, d); h.btn(False, d); time.sleep(.05)
    for _ in range(2): part("rola as Configurações", lambda: (roll("wheel-down"), roll("wheel-up")), .3)
    for y in (300, 409, 449, 300): part("troca de página", lambda: h.click(1000 - 400, y), .5)
if want("welcome"):
    duck("ipc", "open", "welcome", "x"); part("abertura das boas-vindas", lambda: None, 6)
    h.key("alt", "f4"); time.sleep(.5)
for _ in range(3): h.glide(530, 845, 1010, 845, 1); h.glide(1010, 845, 530, 845, 1) # enche o registro, que o KWin grava em blocos
h.close()
rows = [l.split(",") for l in sh(r"cat ~/kwin\ perf*.csv").splitlines()[1:]]; rows = [(int(r[1]) / 1e9, int(r[5]) / 1e9, (int(r[1]) - int(r[2])) / 1e6) for r in rows if len(r) >= 9 and r[1].isdigit()]
if os.environ.get("RAW"): Path(os.environ["RAW"]).write_text(json.dumps([marks, off, rows]))
res = {}
for name, a, b in marks:
    f = [r for r in rows if a + off <= r[0] <= b + off]; g = [(q[0] - p[0], q[1]) for p, q in zip(f, f[1:]) if q[0] - p[0] < .15] # mais que isso é parada, não engasgo
    r = res.setdefault(name, dict(n=0, lost=0, worst=0, first=[], lag=[])); r["n"] += len(f); r["lost"] += sum(max(0, round(d / hz) - 1) for d, hz in g); r["worst"] = max([r["worst"], *(d * 1000 for d, _ in g)])
    if f: r["first"].append((f[0][0] - a - off) * 1000); r["lag"] += [x[2] for x in f]
hz = 1 / rows[0][1]; print(f"{VM}, {hz:.0f} Hz, {' '.join(env) or 'normal'}\n{'':28}{'quadros':>8}{'perdidos':>9}{'pior (ms)':>10}{'resposta':>9}{'desenho até a tela':>20}")
N = L = 0
for name, r in res.items():
    N += r["n"]; L += r["lost"]; med = lambda v: sorted(v)[len(v) // 2] if v else 0
    print(f"{name:28}{r['n']:8}{r['lost']:9}{r['worst']:10.0f}{med(r['first']):9.0f}{med(r['lag']):20.0f}")
print(f"{'total':28}{N:8}{L:9}   {100 * L / max(1, N + L):.0f}% perdidos")
