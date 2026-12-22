#!/usr/bin/env python3
"""Uso: vm-window.py TÍTULO LARGURA ALTURA. Dá à janela do QEMU (X11) um tamanho de tela de verdade: ela nasce em 640x480 e a VM acompanha."""
import ctypes as c, sys, time
x = c.CDLL("libX11.so.6"); P, L, U = c.c_void_p, c.c_long, c.c_ulong
for f, r, a in (("XOpenDisplay", P, [c.c_char_p]), ("XDefaultRootWindow", U, [P]), ("XInternAtom", U, [P, c.c_char_p, c.c_int]), ("XFetchName", c.c_int, [P, U, c.POINTER(c.c_char_p)]),
                ("XGetWindowProperty", c.c_int, [P, U, U, L, L, c.c_int, U] + [P] * 5), ("XMoveResizeWindow", c.c_int, [P, U, c.c_int, c.c_int, c.c_uint, c.c_uint]), ("XGetGeometry", c.c_int, [P, U] + [P] * 7), ("XTranslateCoordinates", c.c_int, [P, U, U, c.c_int, c.c_int] + [P] * 3), ("XDefaultScreen", c.c_int, [P]), ("XDisplayHeight", c.c_int, [P, c.c_int]), ("XSync", c.c_int, [P, c.c_int]), ("XFree", c.c_int, [P])):
    getattr(x, f).restype = r; getattr(x, f).argtypes = a
ERR = c.CFUNCTYPE(c.c_int, P, P)(lambda *_: 0); x.XSetErrorHandler(ERR) # janela que fechou no meio da busca
d = x.XOpenDisplay(None)
if not d: sys.exit("sem X11")
root = x.XDefaultRootWindow(d); want, w, h = sys.argv[1].encode(), int(sys.argv[2]), int(sys.argv[3])
def find():
    kind, size, n, rest, data = U(), c.c_int(), U(), U(), P()
    x.XGetWindowProperty(d, root, x.XInternAtom(d, b"_NET_CLIENT_LIST", 0), 0, 4096, 0, 0, *map(c.byref, (kind, size, n, rest, data)))
    ids = list(c.cast(data, c.POINTER(U))[:n.value]) if data else []
    if data: x.XFree(data)
    for i in ids:
        name = c.c_char_p()
        if x.XFetchName(d, i, c.byref(name)) and name.value and want in name.value: return i
end = time.time() + 10
while not (win := find()) and time.time() < end: time.sleep(.2)
if not win: sys.exit("janela não apareceu")
who, px, py, ow, oh, bw, dep = U(), c.c_int(), c.c_int(), c.c_uint(), c.c_uint(), c.c_uint(), c.c_uint()
x.XGetGeometry(d, win, *map(c.byref, (who, px, py, ow, oh, bw, dep))); x.XTranslateCoordinates(d, win, root, 0, 0, *map(c.byref, (px, py, who)))
x.XMoveResizeWindow(d, win, max(0, px.value - (w - ow.value) // 2), max(70, min(py.value - (h - oh.value) // 2, x.XDisplayHeight(d, x.XDefaultScreen(d)) - h - 20)), w, h); x.XSync(d, 0) # cresce para todos os lados, sem sumir embaixo
