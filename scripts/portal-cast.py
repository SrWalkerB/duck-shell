#!/usr/bin/env python3
"""Roda na VM: pede compartilhamento de tela como um navegador faria e salva um quadro. Uso: portal-cast.py ARQ.png"""
import sys, subprocess, os, gi
gi.require_version('Gio', '2.0')
from gi.repository import Gio, GLib
bus = Gio.bus_get_sync(Gio.BusType.SESSION); loop = GLib.MainLoop(); me = bus.get_unique_name()[1:].replace('.', '_'); n = 0
P = Gio.DBusProxy.new_sync(bus, 0, None, 'org.freedesktop.portal.Desktop', '/org/freedesktop/portal/desktop', 'org.freedesktop.portal.ScreenCast', None)
def ask(method, sig, *args, **opts):
    global n; n += 1; tok = f't{n}'; out = {}
    path = f'/org/freedesktop/portal/desktop/request/{me}/{tok}'
    def got(*a): out['r'] = a[5].unpack(); loop.quit()
    s = bus.signal_subscribe(None, 'org.freedesktop.portal.Request', 'Response', path, None, 0, got)
    P.call_sync(method, GLib.Variant(sig, (*args, {'handle_token': GLib.Variant('s', tok), **opts})), 0, 20000, None)
    loop.run(); bus.signal_unsubscribe(s); code, res = out['r']
    print(method, 'ok' if code == 0 else f'recusado ({code})', flush=True)
    if code: sys.exit(1)
    return res
GLib.timeout_add_seconds(40, lambda: (print('tempo esgotado', flush=True), os._exit(2)))
ses = ask('CreateSession', '(a{sv})', session_handle_token=GLib.Variant('s', 'duck'))['session_handle']
ask('SelectSources', '(oa{sv})', ses, types=GLib.Variant('u', 3), multiple=GLib.Variant('b', False))
node = ask('Start', '(osa{sv})', ses, '')['streams'][0]; print('fonte', node, flush=True)
_, fds = P.call_with_unix_fd_list_sync('OpenPipeWireRemote', GLib.Variant('(oa{sv})', (ses, {})), 0, 5000, None, None)
fd = fds.get(0); os.set_inheritable(fd, True)
r = subprocess.run(['gst-launch-1.0', '-q', 'pipewiresrc', f'fd={fd}', f'path={node[0]}', 'num-buffers=1', 'always-copy=true', '!', 'videoconvert', '!', 'pngenc', '!', 'filesink', f'location={sys.argv[1]}'], pass_fds=[fd], timeout=15, capture_output=True, text=True)
print('quadro', os.path.getsize(sys.argv[1]) if os.path.exists(sys.argv[1]) else r.stderr[-400:], flush=True); loop.run()
