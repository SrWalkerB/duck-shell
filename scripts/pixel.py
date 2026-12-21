#!/usr/bin/env python3
"""Roda na VM: cor de um ponto de um PNG simples (o que o shot.py grava): pixel.py ARQUIVO X Y"""
import struct, sys, zlib
d = open(sys.argv[1], "rb").read(); W, H = struct.unpack(">II", d[16:24]); i, z = 8, b""
while i < len(d): n = struct.unpack(">I", d[i:i + 4])[0]; z += d[i + 8:i + 8 + n] if d[i + 4:i + 8] == b"IDAT" else b""; i += n + 12
r = zlib.decompress(z); at = int(sys.argv[3]) * (W * 3 + 1) + 1 + int(sys.argv[2]) * 3; print(*r[at:at + 3])
