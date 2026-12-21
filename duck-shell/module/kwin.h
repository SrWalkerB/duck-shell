#pragma once
#include <QString>
struct wl_output; struct wl_surface; class QScreen; class QWindow;
struct org_kde_plasma_window_management; struct org_kde_plasma_virtual_desktop_management; struct zkde_screencast_unstable_v1;
struct org_kde_kwin_dpms_manager; struct ext_idle_notifier_v1; struct kde_output_management_v2; struct kde_output_device_registry_v2;

// A conversa com o KWin, pela mesma ligação que o shell já tem aberta. Nulo quando o KWin não autoriza (ver duck-shell.desktop).
struct KWin {
    org_kde_plasma_window_management *windows = nullptr;
    org_kde_plasma_virtual_desktop_management *desktops = nullptr;
    zkde_screencast_unstable_v1 *cast = nullptr;
    kde_output_management_v2 *outputs = nullptr;
    org_kde_kwin_dpms_manager *dpms = nullptr;
    ext_idle_notifier_v1 *idle = nullptr;
    kde_output_device_registry_v2 *displays() const; // só é aberto se alguém pedir a lista de telas
    uint32_t displaysName = 0;
    static KWin &get();
    static wl_surface *surface(QWindow *w);
    static wl_output *output(QScreen *s);
};
