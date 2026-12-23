#include "windows.h"
#include "kwin.h"
#include "org-kde-plasma-virtual-desktop.h"
#include "plasma-window-management.h"
#include <QQuickItem>
#include <QQuickWindow>
#include <algorithm>
#define F(n) ORG_KDE_PLASMA_WINDOW_MANAGEMENT_STATE_##n
using W = org_kde_plasma_window;

template <class T> static void put(Window *w, T &to, const T &v) { if (to != v) { to = v; if (w->ready) emit w->changed(); } }
static Window *self(void *d) { return static_cast<Window *>(d); }
static void nothing(void *, W *, int32_t) {}
static const org_kde_plasma_window_listener windowEvents{
    .title_changed = [](void *d, W *, const char *t) { put(self(d), self(d)->title, QString::fromUtf8(t)); },
    .app_id_changed = [](void *d, W *, const char *a) { put(self(d), self(d)->appId, QString::fromUtf8(a)); },
    .state_changed = [](void *d, W *, uint32_t s) {
        auto w = self(d); if (w->state == s) return;
        const bool list = (w->state ^ s) & F(SKIPTASKBAR); w->state = s;
        if (!w->ready) return;
        emit w->changed();
        if (w->parentWindow) emit w->parentWindow->changed(); // a janela principal acende junto com a caixa dela
        if (list) w->list->update();
    },
    .virtual_desktop_changed = nothing,
    .themed_icon_name_changed = [](void *, W *, const char *) {},
    .unmapped = [](void *d, W *) { auto w = self(d); w->list->all.removeOne(w); if (w->parentWindow) emit w->parentWindow->changed(); w->list->update(); w->deleteLater(); },
    .initial_state = [](void *d, W *) { self(d)->ready = true; if (self(d)->parentWindow) emit self(d)->parentWindow->changed(); self(d)->list->update(); },
    .parent_window = [](void *d, W *, W *p) { self(d)->parentWindow = p ? static_cast<Window *>(wl_proxy_get_user_data(reinterpret_cast<wl_proxy *>(p))) : nullptr; if (self(d)->parentWindow) emit self(d)->parentWindow->changed(); self(d)->list->update(); },
    .geometry = [](void *d, W *, int32_t x, int32_t y, uint32_t w, uint32_t h) { self(d)->rect = QRect(x, y, w, h); },
    .icon_changed = [](void *, W *) {},
    .pid_changed = [](void *d, W *, uint32_t p) { put(self(d), self(d)->pid, int(p)); self(d)->list->update(); },
    .virtual_desktop_entered = [](void *d, W *, const char *id) { auto l = self(d)->desktops; l << QString::fromUtf8(id); l.removeDuplicates(); put(self(d), self(d)->desktops, l); },
    .virtual_desktop_left = [](void *d, W *, const char *id) { auto l = self(d)->desktops; l.removeAll(QString::fromUtf8(id)); put(self(d), self(d)->desktops, l); },
    .application_menu = [](void *, W *, const char *, const char *) {},
    .activity_entered = [](void *, W *, const char *) {},
    .activity_left = [](void *, W *, const char *) {},
    .resource_name_changed = [](void *d, W *, const char *n) { put(self(d), self(d)->resource, QString::fromUtf8(n)); self(d)->list->update(); },
    .client_geometry = [](void *, W *, int32_t, int32_t, uint32_t, uint32_t) {},
    .mapped = [](void *, W *) {},
};

Window::Window(WindowList *list, W *h, const QString &uuid) : QObject(list), list(list), h(h), uuid(uuid) { org_kde_plasma_window_add_listener(h, &windowEvents, this); }
Window::~Window() { org_kde_plasma_window_destroy(h); }
static bool dialog(const Window *w, uint flag) { return std::any_of(w->list->all.begin(), w->list->all.end(), [&](Window *o) { return o->parentWindow == w && (o->state & flag); }); }
bool Window::active() const { return state & F(ACTIVE) || dialog(this, F(ACTIVE)); }
bool Window::attention() const { return state & F(DEMANDS_ATTENTION) || dialog(this, F(DEMANDS_ATTENTION)); }
bool Window::minimized() const { return state & F(MINIMIZED); }
bool Window::maximized() const { return state & F(MAXIMIZED); }
bool Window::fullscreen() const { return state & F(FULLSCREEN); }
bool Window::everywhere() const { return desktops.isEmpty() || state & F(ON_ALL_DESKTOPS); }
bool Window::listed() const { return ready && !(state & F(SKIPTASKBAR)) && !parentWindow; }
void Window::set(uint flag, bool on) { org_kde_plasma_window_set_state(h, flag, on ? flag : 0); }
void Window::activate() { set(F(ACTIVE), true); }
void Window::minimize(bool on) { set(F(MINIMIZED), on); }
void Window::maximize(bool on) { set(F(MAXIMIZED), on); }
void Window::close() { org_kde_plasma_window_close(h); }
void Window::moveTo(const QString &to) {
    const auto old = desktops; org_kde_plasma_window_request_enter_virtual_desktop(h, to.toUtf8().constData());
    for (const auto &d : old) if (d != to) org_kde_plasma_window_request_leave_virtual_desktop(h, d.toUtf8().constData());
}
void Window::setIcon(QQuickItem *item) {
    auto s = item ? KWin::surface(item->window()) : nullptr; if (!s) return;
    const auto p = item->mapToScene({0, 0}).toPoint();
    if (p.x() >= 0 && p.y() >= 0) org_kde_plasma_window_set_minimized_geometry(h, s, p.x(), p.y(), item->width(), item->height());
}

static WindowList *list(void *d) { return static_cast<WindowList *>(d); }
using M = org_kde_plasma_window_management;
static const org_kde_plasma_window_management_listener managerEvents{
    .show_desktop_changed = [](void *d, M *, uint32_t s) { if (list(d)->showing != bool(s)) { list(d)->showing = s; emit list(d)->showingChanged(); } },
    .window = [](void *, M *, uint32_t) {},
    .stacking_order_changed = [](void *, M *, wl_array *) {},
    .stacking_order_uuid_changed = [](void *d, M *, const char *ids) { list(d)->stack = QString::fromUtf8(ids).split(';', Qt::SkipEmptyParts); },
    .window_with_uuid = [](void *d, M *m, uint32_t, const char *id) { list(d)->all << new Window(list(d), org_kde_plasma_window_management_get_window_by_uuid(m, id), QString::fromUtf8(id)); },
    .stacking_order_changed_2 = [](void *, M *) {},
};
using D = org_kde_plasma_virtual_desktop;
static const org_kde_plasma_virtual_desktop_listener desktopEvents{
    .desktop_id = [](void *, D *, const char *) {},
    .name = [](void *, D *, const char *) {},
    .activated = [](void *d, D *h) { list(d)->activated = list(d)->handles.key(h); list(d)->settle(); },
    .deactivated = [](void *, D *) {},
    .done = [](void *, D *) {},
    .removed = [](void *, D *) {},
    .position = [](void *d, D *h, uint32_t i) { auto l = list(d); const auto id = l->handles.key(h); const int from = l->desktops.indexOf(id); if (from >= 0 && int(i) < l->desktops.size() && from != int(i)) { l->desktops.move(from, i); emit l->desktopsChanged(); } },
    .output_entered = [](void *d, D *h, const char *screen) { list(d)->shown[QString::fromUtf8(screen)] = list(d)->handles.key(h); list(d)->settle(); },
};
using DM = org_kde_plasma_virtual_desktop_management;
static const org_kde_plasma_virtual_desktop_management_listener desktopManagerEvents{
    .desktop_created = [](void *d, DM *m, const char *id, uint32_t pos) {
        auto l = list(d); const auto s = QString::fromUtf8(id); if (l->handles.contains(s)) return;
        auto h = org_kde_plasma_virtual_desktop_management_get_virtual_desktop(m, id);
        l->handles.insert(s, h); l->desktops.insert(std::min<qsizetype>(pos, l->desktops.size()), s);
        org_kde_plasma_virtual_desktop_add_listener(h, &desktopEvents, l); emit l->desktopsChanged();
    },
    .desktop_removed = [](void *d, DM *, const char *id) {
        auto l = list(d); const auto s = QString::fromUtf8(id); l->desktops.removeAll(s);
        if (auto h = l->handles.take(s)) org_kde_plasma_virtual_desktop_destroy(h);
        emit l->desktopsChanged();
    },
    .done = [](void *, DM *) {},
    .rows = [](void *, DM *, uint32_t) {},
};

WindowList *WindowList::create(QQmlEngine *, QJSEngine *) {
    static auto one = new WindowList; QJSEngine::setObjectOwnership(one, QJSEngine::CppOwnership); return one;
}
WindowList::WindowList() {
    auto &k = KWin::get();
    if (k.windows) org_kde_plasma_window_management_add_listener(k.windows, &managerEvents, this);
    if (k.desktops) org_kde_plasma_virtual_desktop_management_add_listener(k.desktops, &desktopManagerEvents, this);
}
// Ao entrar de novo na sessão, o KWin volta para a área de antes mas ainda diz que a ativa é a primeira. Só vale se alguma tela a mostra mesmo.
void WindowList::settle() {
    const auto v = shown.values(); const auto now = v.isEmpty() || v.contains(activated) ? activated : v.first();
    if (now != desktop) { desktop = now; emit desktopChanged(); }
}
QList<Window *> WindowList::windows() const { return last; }
void WindowList::update() {
    if (std::exchange(pending, true)) return;
    QMetaObject::invokeMethod(this, [this] {
        pending = false; QList<Window *> now; for (auto w : all) if (w->listed()) now << w;
        if (now != last) { last = now; emit windowsChanged(); }
        int asks = 0; for (auto w : all) if (w->ready && (w->resource + w->appId).contains(QLatin1String("kwin_killer_helper"))) asks = w->pid;
        if (asks != std::exchange(killer, asks)) emit killerChanged();
    }, Qt::QueuedConnection);
}
Window *WindowList::at(const QPointF &p) const {
    Window *best = nullptr; qsizetype top = -1;
    for (auto w : all) if (const auto z = stack.indexOf(w->uuid); z > top && w->ready && (w->listed() || w->parentWindow) && !w->minimized() && (w->everywhere() || w->desktops.contains(desktop)) && w->rect.contains(p.toPoint())) { best = w; top = z; }
    return best;
}
void WindowList::goDesktop(const QString &id) { if (auto h = handles.value(id)) org_kde_plasma_virtual_desktop_request_activate(h); }
void WindowList::showDesktop(bool on) { if (auto m = KWin::get().windows) org_kde_plasma_window_management_show_desktop(m, on); }
