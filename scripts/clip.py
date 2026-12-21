#!/usr/bin/env python3
"""Roda na VM: abre uma janelinha comum e diz o que há na área de transferência, como outro app veria."""
import gi, sys
gi.require_version("Gtk", "4.0")
from gi.repository import Gtk, GLib
app = Gtk.Application()
def go(a):
    w = Gtk.ApplicationWindow(application=a, title="clip"); w.present(); c = w.get_clipboard()
    def look():
        kinds = c.get_formats().get_mime_types() or []; print("tipos", *kinds, flush=True)
        if any("text/plain" in k for k in kinds): c.read_text_async(None, lambda s, r: (print("texto", s.read_text_finish(r), flush=True), a.quit()))
        else: a.quit()
    GLib.timeout_add(700, look); GLib.timeout_add(4000, a.quit)
app.connect("activate", go); app.run([])
