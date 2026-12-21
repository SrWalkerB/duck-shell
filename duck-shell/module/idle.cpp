#include "idle.h"
#include "ext-idle-notify-v1.h"
#include "kwin.h"
#include <QGuiApplication>

IdleTimer::~IdleTimer() { drop(); }
void IdleTimer::drop() { if (asked) ext_idle_notification_v1_destroy(asked); asked = nullptr; }
void IdleTimer::set(bool on) { if (idle == on) return; idle = on; emit idleChanged(); }
void IdleTimer::setRunning(bool on) { if (running == on) return; running = on; emit changed(); restart(); }
void IdleTimer::setSeconds(double s) { if (seconds == s) return; seconds = s; emit changed(); restart(); }
void IdleTimer::restart() {
    if (!ready) return;
    drop(); set(false);
    auto app = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>(); auto from = KWin::get().idle;
    if (!running || seconds <= 0 || !app || !app->seat() || !from) return;
    asked = ext_idle_notifier_v1_get_idle_notification(from, uint32_t(seconds * 1000), app->seat());
    static const ext_idle_notification_v1_listener l{
        [](void *me, ext_idle_notification_v1 *) { static_cast<IdleTimer *>(me)->set(true); },
        [](void *me, ext_idle_notification_v1 *) { static_cast<IdleTimer *>(me)->set(false); }};
    ext_idle_notification_v1_add_listener(asked, &l, this);
}
