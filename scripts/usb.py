#!/usr/bin/env python3
"""Pendrive de mentira numa VM: scripts/usb.py VM plug|pull [NOME] [vfat|exfat|ext4|raw] [MB] [MB por segundo]

plug conecta e pull arranca, como a mão faria. O conteúdo fica em vm/usb/NOME.img e continua lá na próxima vez. raw deixa sem formatar."""
import json, pathlib, socket, subprocess, sys, time
ROOT = pathlib.Path(__file__).resolve().parent.parent
if len(sys.argv) < 3 or sys.argv[2] not in ("plug", "pull"): sys.exit(__doc__)
vm, op = sys.argv[1:3]; name, fs, mb, speed = (sys.argv[3:] + ["PATO", "vfat", "256", "0"][len(sys.argv) - 3:])[:4]; img = ROOT / f"vm/usb/{vm}-{name}.img"; dev = "usb-" + name.lower()
s = socket.socket(socket.AF_UNIX)
try: s.connect(str(ROOT / "vm" / vm / "qmp.sock"))
except OSError: sys.exit(f"A VM {vm} está desligada. Ligue com: scripts/vm.sh -n {vm} start")
f = s.makefile("rw")
def cmd(name, ok=(), **a):
    f.write(json.dumps({"execute": name, "arguments": a}) + "\n"); f.flush()
    while True:
        r = json.loads(f.readline())
        if "return" in r: return r["return"]
        if "error" in r:
            if any(w in r["error"]["desc"] for w in ok): return None
            sys.exit(r["error"]["desc"])
f.readline(); cmd("qmp_capabilities")
if op == "pull":
    cmd("device_del", id=dev); time.sleep(.6); cmd("blockdev-del", **{"node-name": dev + "-slow"}, ok=("Failed to find",)); cmd("blockdev-del", **{"node-name": dev}, ok=("Failed to find",)); cmd("object-del", id=dev + "-speed", ok=("not found",)); sys.exit()
if not img.exists():
    img.parent.mkdir(exist_ok=True)
    with open(img, "wb") as i: i.truncate(int(mb) << 20)
    mk = {"vfat": ["mkfs.vfat", "-n", name[:11].upper()], "exfat": ["mkfs.exfat", "-L", name], "ext4": ["mkfs.ext4", "-q", "-L", name, "-E", "root_owner=1000:1000"]}.get(fs)
    if mk: subprocess.run([*mk, img], check=True, stdout=subprocess.DEVNULL)
cmd("device_add", driver="qemu-xhci", id="duckusb", ok=("Duplicate",)); time.sleep(.3)
cmd("blockdev-add", driver="raw", **{"node-name": dev}, file={"driver": "file", "filename": str(img)}, ok=("Duplicate", "already"))
if int(speed): # pendrive lento
    cmd("object-add", **{"qom-type": "throttle-group", "id": dev + "-speed", "limits": {"bps-write": int(speed) << 20}}); cmd("blockdev-add", driver="throttle", **{"node-name": dev + "-slow", "throttle-group": dev + "-speed"}, file=dev)
cmd("device_add", driver="usb-storage", id=dev, drive=dev + ("-slow" if int(speed) else ""), bus="duckusb.0", removable=True, serial=name)
