#include "displays.h"
#include "lang.h"
#include "kde-output-device-v2.h"
#include "kde-output-management-v2.h"
#include "kwin.h"
#include <QList>
#include <cstring>
struct Mode { kde_output_device_mode_v2 *h; int w = 0, y = 0, hz = 0; bool best = false, gone = false; };
struct Out { kde_output_device_v2 *h; QString name, model; double scale = 1; QList<Mode *> modes; Mode *now = nullptr; bool on = true; };
static QList<Out *> outs; static Displays *self;

// Um só "ouvinte" para cada tipo: o KWin manda dezenas de mensagens e só meia dúzia interessa.
static int modeEvent(const void *, void *t, uint32_t, const wl_message *m, wl_argument *a) {
    auto d = static_cast<Mode *>(wl_proxy_get_user_data(static_cast<wl_proxy *>(t))); const auto is = [&](const char *n) { return !strcmp(m->name, n); };
    if (is("size")) { d->w = a[0].i; d->y = a[1].i; } else if (is("refresh")) d->hz = a[0].i; else if (is("preferred")) d->best = true; else if (is("removed")) d->gone = true;
    return 0;
}
static int outEvent(const void *, void *t, uint32_t, const wl_message *m, wl_argument *a) {
    auto o = static_cast<Out *>(wl_proxy_get_user_data(static_cast<wl_proxy *>(t))); const auto is = [&](const char *n) { return !strcmp(m->name, n); };
    if (is("mode")) { auto p = reinterpret_cast<wl_proxy *>(a[0].o); auto d = new Mode{reinterpret_cast<kde_output_device_mode_v2 *>(p)}; o->modes << d; wl_proxy_add_dispatcher(p, modeEvent, nullptr, d); }
    else if (is("current_mode")) o->now = a[0].o ? static_cast<Mode *>(wl_proxy_get_user_data(reinterpret_cast<wl_proxy *>(a[0].o))) : nullptr;
    else if (is("geometry")) o->model = QString::fromUtf8(a[6].s);
    else if (is("scale")) o->scale = wl_fixed_to_double(a[0].f);
    else if (is("name")) o->name = QString::fromUtf8(a[0].s);
    else if (is("enabled")) o->on = a[0].i;
    else if (is("removed")) { outs.removeOne(o); emit self->changed(); }
    else if (is("done")) emit self->changed();
    return 0;
}
static int registryEvent(const void *, void *, uint32_t, const wl_message *m, wl_argument *a) {
    if (!strcmp(m->name, "output")) { auto p = reinterpret_cast<wl_proxy *>(a[0].o); auto o = new Out{reinterpret_cast<kde_output_device_v2 *>(p)}; outs << o; wl_proxy_add_dispatcher(p, outEvent, nullptr, o); }
    return 0;
}
Displays *Displays::create(QQmlEngine *, QJSEngine *) { static auto one = new Displays; QJSEngine::setObjectOwnership(one, QJSEngine::CppOwnership); return one; }
Displays::Displays() { self = this; if (auto r = KWin::get().displays()) wl_proxy_add_dispatcher(reinterpret_cast<wl_proxy *>(r), registryEvent, nullptr, this); }
QVariantList Displays::list() const {
    QVariantList l;
    for (auto o : outs) if (o->on && !o->name.isEmpty()) {
        QVariantList modes; int now = -1;
        for (int i = 0; i < o->modes.size(); i++) { auto m = o->modes[i]; if (m == o->now) now = i; modes << QVariantMap{{"width", m->w}, {"height", m->y}, {"hz", m->hz / 1000.0}, {"best", m->best}, {"gone", m->gone}}; }
        l << QVariantMap{{"name", o->name}, {"model", o->model}, {"scale", o->scale}, {"mode", now}, {"modes", modes}};
    }
    return l;
}
static void apply(const QString &name, auto change) {
    auto m = KWin::get().outputs; if (!m) return;
    for (auto o : outs) if (o->name == name) {
        auto c = kde_output_management_v2_create_configuration(m); if (!change(c, o)) return kde_output_configuration_v2_destroy(c);
        static const kde_output_configuration_v2_listener events{
            .applied = [](void *, kde_output_configuration_v2 *c) { kde_output_configuration_v2_destroy(c); },
            .failed = [](void *, kde_output_configuration_v2 *c) { kde_output_configuration_v2_destroy(c); emit self->failed(say("A tela não aceitou esta mudança.")); },
            .failure_reason = [](void *, kde_output_configuration_v2 *, const char *why) { qWarning("Duck: resolução: %s", why); }};
        kde_output_configuration_v2_add_listener(c, &events, nullptr); kde_output_configuration_v2_apply(c); return;
    }
}
void Displays::setMode(const QString &name, int i) { apply(name, [i](auto c, Out *o) { if (i < 0 || i >= o->modes.size() || o->modes[i]->gone) return false; kde_output_configuration_v2_mode(c, o->h, o->modes[i]->h); return true; }); }
void Displays::setScale(const QString &name, double s) { apply(name, [s](auto c, Out *o) { kde_output_configuration_v2_scale(c, o->h, wl_fixed_from_double(s)); return true; }); }
