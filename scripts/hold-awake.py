#!/usr/bin/env python3
"""Roda na VM: pede para o computador não dormir, como fazem navegadores e players: hold-awake.py screensaver|power|portal SEGUNDOS"""
import sys, time, gi
gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib
bus = Gio.bus_get_sync(Gio.BusType.SESSION); V = GLib.Variant
call = lambda *a: bus.call_sync(*a, None, 0, 5000, None)
if sys.argv[1] == "screensaver": call("org.freedesktop.ScreenSaver", "/ScreenSaver", "org.freedesktop.ScreenSaver", "Inhibit", V("(ss)", ("Filme", "Vídeo tocando")))
if sys.argv[1] == "power": call("org.freedesktop.PowerManagement", "/org/freedesktop/PowerManagement/Inhibit", "org.freedesktop.PowerManagement.Inhibit", "Inhibit", V("(ss)", ("Download", "Baixando")))
if sys.argv[1] == "portal": call("org.freedesktop.portal.Desktop", "/org/freedesktop/portal/desktop", "org.freedesktop.portal.Inhibit", "Inhibit", V("(sua{sv})", ("", 12, {"reason": V("s", "Chamada")})))
time.sleep(float(sys.argv[2]))
