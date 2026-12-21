#!/usr/bin/env python3
"""Controla a VM por fora (VM_NAME=dms|kwin escolhe outra): qmp.py shot ARQ.png | click X Y | drag X1 Y1 X2 Y2 | double X Y | right X Y | down X Y, glide X1 Y1 X2 Y2, up | hold TECLA, release TECLA | key meta_l-spc | powerbutton | wake | sleep S (encadeáveis)."""
import json, os, pathlib, socket, subprocess, sys, time
ROOT = pathlib.Path(__file__).resolve().parent.parent
NAME = os.environ.get("VM_NAME", "main")
W, H = 1600, 900
s = socket.socket(socket.AF_UNIX); s.connect(str(ROOT / "vm" / ("" if NAME == "main" else NAME) / "qmp.sock"))
f = s.makefile("rw")
def cmd(name, **a):
    f.write(json.dumps({"execute": name, "arguments": a}) + "\n"); f.flush()
    while True:
        r = json.loads(f.readline())
        if "error" in r: sys.exit(r["error"]["desc"])
        if "return" in r: return
f.readline(); cmd("qmp_capabilities")
def btn(down, b="left"): cmd("input-send-event", events=[{"type": "btn", "data": {"down": down, "button": b}}])
def tap(name, down): cmd("input-send-event", events=[{"type": "key", "data": {"down": down, "key": {"type": "qcode", "data": name}}}])
def move(x, y, wait=.15):
    cmd("input-send-event", events=[{"type": "abs", "data": {"axis": k, "value": v}} for k, v in (("x", x*32767//W), ("y", y*32767//H))])
    time.sleep(wait)
a = sys.argv[1:]
while a:
    op = a.pop(0)
    if op == "shot":
        with open(a.pop(0), "wb") as out:
            subprocess.run([ROOT / "scripts/vm.sh", "ssh", "bash /mnt/project/scripts/shot.sh"], stdout=out, check=True)
    elif op == "sleep": time.sleep(float(a.pop(0)))
    elif op == "drag":
        x, y, x2, y2 = (int(a.pop(0)) for _ in range(4))
        move(x, y); btn(True)
        for i in range(1, 11): move(x + (x2-x)*i//10, y + (y2-y)*i//10, .03)
        btn(False)
    elif op == "down": move(int(a.pop(0)), int(a.pop(0))); btn(True) # down X Y ... glide X Y ... up
    elif op == "up": btn(False); time.sleep(.15)
    elif op == "glide":
        x, y, x2, y2 = (int(a.pop(0)) for _ in range(4)) # glide X1 Y1 X2 Y2, com o botão como estiver
        for i in range(1, 11): move(x + (x2-x)*i//10, y + (y2-y)*i//10, .03)
    elif op == "right": move(int(a.pop(0)), int(a.pop(0))); btn(True, "right"); time.sleep(.08); btn(False, "right"); time.sleep(.2)
    elif op == "double":
        move(int(a.pop(0)), int(a.pop(0)))
        for _ in range(2): btn(True); time.sleep(.05); btn(False); time.sleep(.07)
    elif op in ("hold", "release"): tap(a.pop(0), op == "hold"); time.sleep(.05) # hold ctrl ... release ctrl
    elif op == "move": move(int(a.pop(0)), int(a.pop(0)))
    elif op == "click":
        move(int(a.pop(0)), int(a.pop(0))); btn(True); time.sleep(.08); btn(False); time.sleep(.15)
    elif op == "wheel": # wheel X Y up|down
        move(int(a.pop(0)), int(a.pop(0))); w = "wheel-" + a.pop(0)
        for d in (True, False): cmd("input-send-event", events=[{"type": "btn", "data": {"down": d, "button": w}}])
    elif op == "powerbutton": cmd("system_powerdown") # o botão de ligar do gabinete
    elif op == "wake": cmd("system_wakeup") # acorda a VM suspensa
    elif op == "text":
        for c in a.pop(0): cmd("send-key", keys=[{"type": "qcode", "data": {" ": "spc"}.get(c, c)}]); time.sleep(.04)
    elif op == "key": cmd("send-key", keys=[{"type": "qcode", "data": k} for k in a.pop(0).split("-")])
    else: sys.exit(__doc__)
