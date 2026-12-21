#include "kwin.h"
#include "dpms.h"
#include "ext-idle-notify-v1.h"
#include "kde-output-device-v2.h"
#include "kde-output-management-v2.h"
#include "org-kde-plasma-virtual-desktop.h"
#include "plasma-window-management.h"
#include "zkde-screencast-unstable-v1.h"
#include <QGuiApplication>
#include <QDebug>
#include <QScreen>
#include <QWindow>
#include <algorithm>
#include <cstring>
#include <qpa/qplatformnativeinterface.h>
#include <wayland-client.h>

static void global(void *data, wl_registry *r, uint32_t name, const char *iface, uint32_t version) {
    auto k = static_cast<KWin *>(data);
    auto take = [&](auto *&to, const wl_interface &i, uint32_t max) {
        if (!to && !strcmp(iface, i.name)) to = static_cast<std::remove_reference_t<decltype(to)>>(wl_registry_bind(r, name, &i, std::min(version, max)));
    };
    take(k->windows, org_kde_plasma_window_management_interface, 16);
    take(k->desktops, org_kde_plasma_virtual_desktop_management_interface, 3);
    take(k->cast, zkde_screencast_unstable_v1_interface, 5); // a 6 troca o número do vídeo por outro que o portal não usa
    take(k->idle, ext_idle_notifier_v1_interface, 1);
    take(k->dpms, org_kde_kwin_dpms_manager_interface, 1);
    take(k->outputs, kde_output_management_v2_interface, 12);
    if (!strcmp(iface, kde_output_device_registry_v2_interface.name) && version >= 21) k->displaysName = name;
}
static void gone(void *, wl_registry *, uint32_t) {}

KWin &KWin::get() {
    static KWin k = [] {
        KWin k;
        auto app = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>();
        if (!app) { qWarning("Duck: só funciona em Wayland"); return k; }
        // Fila à parte só para a lista de recursos; assim a espera não mexe nos eventos do Qt.
        auto queue = wl_display_create_queue(app->display());
        auto display = static_cast<wl_display *>(wl_proxy_create_wrapper(app->display()));
        wl_proxy_set_queue(reinterpret_cast<wl_proxy *>(display), queue);
        auto reg = wl_display_get_registry(display);
        wl_proxy_wrapper_destroy(display);
        static const wl_registry_listener l{global, gone};
        wl_registry_add_listener(reg, &l, &k);
        wl_display_roundtrip_queue(app->display(), queue);
        for (void *p : {(void *)k.windows, (void *)k.desktops, (void *)k.cast, (void *)k.outputs, (void *)k.dpms, (void *)k.idle}) if (p) wl_proxy_set_queue(static_cast<wl_proxy *>(p), nullptr);
        wl_registry_destroy(reg);
        wl_event_queue_destroy(queue);
        if (!k.windows || !k.desktops || !k.cast) qWarning("Duck: o KWin não liberou a lista de janelas ou as miniaturas");
        return k;
    }();
    return k;
}
wl_surface *KWin::surface(QWindow *w) { return w && w->handle() ? static_cast<wl_surface *>(QGuiApplication::platformNativeInterface()->nativeResourceForWindow("surface", w)) : nullptr; }
wl_output *KWin::output(QScreen *s) { return s ? static_cast<wl_output *>(QGuiApplication::platformNativeInterface()->nativeResourceForScreen("output", s)) : nullptr; }
kde_output_device_registry_v2 *KWin::displays() const {
    auto app = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>(); if (!app || !displaysName) return nullptr;
    auto reg = wl_display_get_registry(app->display());
    static const wl_registry_listener none{[](void *, wl_registry *, uint32_t, const char *, uint32_t) {}, gone};
    wl_registry_add_listener(reg, &none, nullptr);
    return static_cast<kde_output_device_registry_v2 *>(wl_registry_bind(reg, displaysName, &kde_output_device_registry_v2_interface, 21));
}
