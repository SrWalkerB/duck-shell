#!/usr/bin/env python3
"""O ajudante que solta na VM as teclas que o PC já soltou (vm-window.py): scripts/test-vmkeys.py VM. A VM faz papel de PC, com uma janela e um QEMU de mentira, para não mexer na sua tela."""
from duck import *
FAKE = r'''
import ctypes as c, json, os, socket, threading, time
x = c.CDLL("libX11.so.6"); P, U = c.c_void_p, c.c_ulong; x.XOpenDisplay.restype = P
x.XDefaultRootWindow.restype = x.XCreateSimpleWindow.restype = U; x.XDefaultRootWindow.argtypes = [P]
x.XCreateSimpleWindow.argtypes = [P, U] + [c.c_int] * 2 + [c.c_uint] * 3 + [U] * 2; x.XStoreName.argtypes = [P, U, c.c_char_p]; x.XMapWindow.argtypes = [P, U]; x.XFlush.argtypes = [P]
d = x.XOpenDisplay(None); w = x.XCreateSimpleWindow(d, x.XDefaultRootWindow(d), 500, 300, 500, 300, 0, 0, 0xffffff); x.XStoreName(d, w, b"QEMU (faz de conta)"); x.XMapWindow(d, w); x.XFlush(d)
s = socket.socket(socket.AF_UNIX); s.bind("/tmp/vmkeys.sock"); s.listen()
while True:
    k, _ = s.accept(); f = k.makefile("rw"); f.write('{"QMP": {}}\n'); f.flush()
    for l in f:
        m = json.loads(l)
        for e in m.get("arguments", {}).get("events", []): print(e["data"]["key"]["data"], "desce" if e["data"]["down"] else "sobe", file=open("/tmp/vmkeys.log", "a"), flush=True)
        f.write('{"return": {}}\n'); f.flush()
'''
X = "export DISPLAY=:0 XAUTHORITY=$(ls /run/user/1000/xauth_* | head -1); "
def log(): return sh("cat /tmp/vmkeys.log; : > /tmp/vmkeys.log").split("\n")
def saw(*a): do(*a, "sleep", .5); return log()
def stop(): sh("pkill -f [v]mkeys-fake; rm -f /tmp/vmkeys*; true")
stop(); fresh(); duck("sh", "cat > /tmp/vmkeys-fake.py", data=FAKE)
sh(X + "setsid -f python3 /tmp/vmkeys-fake.py </dev/null >/tmp/vmkeys.err 2>&1; sleep 1.5; setsid -f python3 /mnt/project/scripts/vm-window.py 'faz de conta' /tmp/vmkeys.sock </dev/null >>/tmp/vmkeys.err 2>&1; sleep 1; : > /tmp/vmkeys.log")
do("click", 750, 450, "sleep", .4); log()
eq("Alt apertada e solta", saw("hold", "alt", "sleep", .3, "release", "alt"), ["alt desce", "alt sobe"])
eq("letras não passam por ele", saw("text", "abc"), [""])
got = saw("hold", "meta_l", "sleep", .2, "hold", "spc", "sleep", .1, "release", "spc", "sleep", .6); eq("atalho pego no meio (Super + Espaço), ainda com a tecla apertada", (probe()["search"], "meta_l sobe" in got, "alt sobe" in got), (True, True, True))
do("release", "meta_l", "sleep", .2, "key", "esc", "sleep", .5); got = log(); eq("na volta, nada fica preso", [l for l in got if "desce" in l], [])
eq("e o próximo aperto vale", saw("hold", "meta_l", "sleep", .2, "release", "meta_l")[:1], ["meta_l desce"])
do("key", "esc", "sleep", .4); cpu = "awk '{print $14+$15}' /proc/$(pgrep -f '[v]m-window.py faz')/stat"; a = int(sh(cpu)); time.sleep(10); eq("gasta menos de 1% de processador", int(sh(cpu)) - a < 10, True)
sh("pkill -f [v]mkeys-fake; sleep 1"); eq("fecha junto com a janela", sh("pgrep -f '[v]m-window.py faz'"), ""); eq("sem erro", sh("cat /tmp/vmkeys.err"), ""); stop(); end()
