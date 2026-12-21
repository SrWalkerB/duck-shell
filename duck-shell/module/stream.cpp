#include "stream.h"
#include "kwin.h"
#include "zkde-screencast-unstable-v1.h"
#include <QDebug>
#include <QGuiApplication>
#include <QScreen>
#include <utility>
using S = zkde_screencast_stream_unstable_v1;
static Stream *self(void *d) { return static_cast<Stream *>(d); }
static const zkde_screencast_stream_unstable_v1_listener events{
    .closed = [](void *d, S *) { self(d)->stop(); emit self(d)->ended(); },
    .created = [](void *d, S *, uint32_t node) { self(d)->setNode(node); },
    .failed = [](void *d, S *, const char *why) { qWarning() << "Duck: o KWin não mandou a imagem:" << why; self(d)->stop(); emit self(d)->ended(); },
    .serial = [](void *, S *, uint32_t, uint32_t) {},
};
void Stream::listen() { zkde_screencast_stream_unstable_v1_add_listener(stream, &events, this); }
void Stream::stop() { if (auto s = std::exchange(stream, nullptr)) zkde_screencast_stream_unstable_v1_close(s); setNode(0); }
void Stream::setWindow(const QString &uuid) {
    if (uuid == window) return;
    stop(); window = uuid; emit sourceChanged();
    if (auto c = KWin::get().cast; c && !uuid.isEmpty()) { stream = zkde_screencast_unstable_v1_stream_window(c, uuid.toUtf8().constData(), pointer); listen(); }
}
void Stream::setScreen(const QString &name) {
    if (name == screen) return;
    stop(); screen = name; emit sourceChanged();
    for (auto s : qGuiApp->screens()) if (s->name() == name)
        if (auto o = KWin::output(s); o && KWin::get().cast) { stream = zkde_screencast_unstable_v1_stream_output(KWin::get().cast, o, pointer); listen(); }
}
