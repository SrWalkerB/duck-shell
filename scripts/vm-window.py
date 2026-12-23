#!/usr/bin/env python3
"""Cuida da janela do QEMU (X11).
vm-window.py TÍTULO LARGURA ALTURA: dá a ela um tamanho de tela de verdade; ela nasce em 640x480 e a VM acompanha.
vm-window.py TÍTULO SOQUETE_QMP: fica junto da janela até ela fechar e solta na VM as teclas que o PC já soltou. Quando o GNOME pega um atalho
(Super + Espaço, Alt + Tab), o QEMU pode não ver a tecla subir; com Alt e Super presas na VM, o terminal não escreve nada."""
import ctypes as c, json, socket, sys, time
x = c.CDLL("libX11.so.6"); P, L, U = c.c_void_p, c.c_long, c.c_ulong
for f, r, a in (("XOpenDisplay", P, [c.c_char_p]), ("XDefaultRootWindow", U, [P]), ("XInternAtom", U, [P, c.c_char_p, c.c_int]), ("XFetchName", c.c_int, [P, U, c.POINTER(c.c_char_p)]),
                ("XGetWindowProperty", c.c_int, [P, U, U, L, L, c.c_int, U] + [P] * 5), ("XMoveResizeWindow", c.c_int, [P, U, c.c_int, c.c_int, c.c_uint, c.c_uint]), ("XGetGeometry", c.c_int, [P, U] + [P] * 7), ("XTranslateCoordinates", c.c_int, [P, U, U, c.c_int, c.c_int] + [P] * 3), ("XDefaultScreen", c.c_int, [P]), ("XDisplayHeight", c.c_int, [P, c.c_int]), ("XSync", c.c_int, [P, c.c_int]), ("XQueryKeymap", c.c_int, [P, c.c_char_p]), ("XGetInputFocus", c.c_int, [P, P, P]), ("XFree", c.c_int, [P])):
    getattr(x, f).restype = r; getattr(x, f).argtypes = a
ERR = c.CFUNCTYPE(c.c_int, P, P)(lambda *_: 0); x.XSetErrorHandler(ERR) # janela que fechou no meio da busca
d = x.XOpenDisplay(None)
if not d: sys.exit("sem X11")
root = x.XDefaultRootWindow(d); want = sys.argv[1].encode()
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
MODS = {37: "ctrl", 105: "ctrl_r", 50: "shift", 62: "shift_r", 64: "alt", 108: "alt_r", 133: "meta_l", 134: "meta_r"} # código da tecla no X: nome no QEMU
def tell(keys, down): # conecta só na hora: o soquete atende um de cada vez, e os outros scripts também o usam
    try:
        with socket.socket(socket.AF_UNIX) as s:
            s.settimeout(2); s.connect(sys.argv[2]); f = s.makefile("rw"); f.readline()
            for m in ({"execute": "qmp_capabilities"}, {"execute": "input-send-event", "arguments": {"events": [{"type": "key", "data": {"down": down, "key": {"type": "qcode", "data": MODS[k]}}} for k in keys]}}):
                f.write(json.dumps(m) + "\n"); f.flush()
                while not {"return", "error"} & json.loads(f.readline() or '{"error": 0}').keys(): pass
    except (OSError, ValueError): pass
def watch():
    raw, focus, how, last = c.create_string_buffer(32), U(), c.c_int(), None
    held, up = set(), {k: 0 for k in MODS} # apertadas agora; as soltas que falta avisar, e desde quando
    while x.XFetchName(d, win, c.byref(name := c.c_char_p())): # some quando a janela fecha
        x.XFree(name)
        x.XQueryKeymap(d, raw); x.XGetInputFocus(d, c.byref(focus), c.byref(how)); now = time.time(); mine = focus.value == win
        on = {k for k in MODS if mine and raw.raw[k >> 3] >> (k & 7) & 1}
        if mine != last: up, last = {k: now for k in MODS}, mine
        if on - held: tell(on - held, True) # o QEMU que perdeu a subida também ignora o próximo aperto
        up |= {k: now for k in held - on}; held = on
        up = {k: t for k, t in up.items() if k not in on}
        if late := [k for k, t in up.items() if now - t > .1]: tell(late, False); up = {k: t for k, t in up.items() if k not in late}
        time.sleep(.025)
if len(sys.argv) == 3: watch(); sys.exit()
w, h = int(sys.argv[2]), int(sys.argv[3]); who, px, py, ow, oh, bw, dep = U(), c.c_int(), c.c_int(), c.c_uint(), c.c_uint(), c.c_uint(), c.c_uint()
x.XGetGeometry(d, win, *map(c.byref, (who, px, py, ow, oh, bw, dep))); x.XTranslateCoordinates(d, win, root, 0, 0, *map(c.byref, (px, py, who)))
x.XMoveResizeWindow(d, win, max(0, px.value - (w - ow.value) // 2), max(70, min(py.value - (h - oh.value) // 2, x.XDisplayHeight(d, x.XDefaultScreen(d)) - h - 20)), w, h); x.XSync(d, 0) # cresce para todos os lados, sem sumir embaixo
