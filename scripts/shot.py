#!/usr/bin/env python3
"""Roda na VM: print da tela inteira pelo KWin, PNG no stdout. Não depende de app nenhum."""
import os, struct, sys, zlib, gi
gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib
r, w = os.pipe(); fds = Gio.UnixFDList.new(); i = fds.append(w); os.close(w)
import threading; data = bytearray()
def read():
    while b := os.read(r, 1 << 20): data.extend(b)
t = threading.Thread(target=read); t.start()
bus = Gio.bus_get_sync(Gio.BusType.SESSION)
res, _ = bus.call_with_unix_fd_list_sync("org.kde.KWin", "/org/kde/KWin/ScreenShot2", "org.kde.KWin.ScreenShot2", "CaptureWorkspace", GLib.Variant("(a{sv}h)", ({"include-cursor": GLib.Variant("b", False)}, i)), None, 0, 8000, fds, None)
del fds; t.join(8); m = res.unpack()[0]; W, H, S = m["width"], m["height"], m["stride"]
rows = bytearray(); R, B = (0, 2) if m["format"] in (16, 17, 18) else (2, 0)  # formatos do Qt: RGBA ou BGRA
for y in range(H):
    l = data[y * S:y * S + W * 4]; o = bytearray(W * 3); o[0::3], o[1::3], o[2::3] = l[R::4], l[1::4], l[B::4]; rows += b"\0" + o
c = lambda k, d: struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d))
sys.stdout.buffer.write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 2, 0, 0, 0)) + c(b"IDAT", zlib.compress(bytes(rows), 1)) + c(b"IEND", b""))
