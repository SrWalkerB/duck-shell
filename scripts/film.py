#!/usr/bin/env python3
"""Roda na VM: filma a tela por alguns segundos e manda um tar com quadros PNG pela metade do tamanho: film.py SEGUNDOS. O nome do quadro é o tempo em ms."""
import io, os, struct, sys, tarfile, threading, time, zlib, gi
gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib
bus = Gio.bus_get_sync(Gio.BusType.SESSION); shots = []; start = time.time()
while (now := time.time() - start) < float(sys.argv[1]):
    r, w = os.pipe(); fds = Gio.UnixFDList.new(); i = fds.append(w); os.close(w); data = bytearray()
    def read():
        while b := os.read(r, 1 << 20): data.extend(b)
    t = threading.Thread(target=read); t.start()
    res, _ = bus.call_with_unix_fd_list_sync("org.kde.KWin", "/org/kde/KWin/ScreenShot2", "org.kde.KWin.ScreenShot2", "CaptureWorkspace", GLib.Variant("(a{sv}h)", ({}, i)), None, 0, 8000, fds, None)
    del fds; t.join(8); os.close(r); shots.append((int(now * 1000), res.unpack()[0], data)); time.sleep(.02)
out = tarfile.open(fileobj=sys.stdout.buffer, mode="w|"); c = lambda k, d: struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d)); last = None
for ms, m, data in shots:
    W, H, S = m["width"], m["height"], m["stride"]; R, B = (0, 2) if m["format"] in (16, 17, 18) else (2, 0); rows = bytearray()
    if data == last: continue
    last = data
    for y in range(0, H, 2):
        l = data[y * S:y * S + W * 4]; o = bytearray(W // 2 * 3); o[0::3], o[1::3], o[2::3] = l[R::8], l[1::8], l[B::8]; rows += b"\0" + o
    png = b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", W // 2, H // 2, 8, 2, 0, 0, 0)) + c(b"IDAT", zlib.compress(bytes(rows), 1)) + c(b"IEND", b"")
    i = tarfile.TarInfo(f"{ms:05}.png"); i.size = len(png); out.addfile(i, io.BytesIO(png))
out.close()
