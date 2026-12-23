#include "power.h"
#include "dpms.h"
#include "kwin.h"
#include <QGuiApplication>
#include <QScreen>
using namespace Qt::StringLiterals;
static const auto Agent = u"org.kde.Solid.PowerManagement.PolicyAgent"_s, Old = u"org.freedesktop.PowerManagement"_s, OldInhibit = u"org.freedesktop.PowerManagement.Inhibit"_s;
static const auto AgentPath = u"/org/kde/Solid/PowerManagement/PolicyAgent"_s, OldPath = u"/org/freedesktop/PowerManagement/Inhibit"_s;

Power *Power::one() { static auto p = new Power; return p; }
Power *Power::create(QQmlEngine *, QJSEngine *) { QJSEngine::setObjectOwnership(one(), QJSEngine::CppOwnership); return one(); }
Power::Power() {
    auto bus = QDBusConnection::sessionBus();
    watch.setConnection(bus); watch.setWatchMode(QDBusServiceWatcher::WatchForUnregistration);
    // Quem fecha sem avisar não segura mais nada.
    connect(&watch, &QDBusServiceWatcher::serviceUnregistered, this, [this](const QString &who) { watch.removeWatchedService(who); if (all.removeIf([&](auto h) { return h->from == who; })) emit changed(); });
    bus.registerVirtualObject(AgentPath, this); bus.registerVirtualObject(OldPath, this);
    if (!bus.registerService(Agent) || !bus.registerService(Old) || !bus.registerService(OldInhibit)) qWarning("Duck: outro programa já cuida da energia");
    QDBusConnection::systemBus().connect(u"org.freedesktop.login1"_s, u"/org/freedesktop/login1"_s, u"org.freedesktop.login1.Manager"_s, u"PrepareForSleep"_s, this, SLOT(sleeping(bool)));
}
void Power::sleeping(bool before) { if (!before) emit woke(); }

void Power::screens(bool on) {
    auto m = KWin::get().dpms; if (!m) return;
    for (auto s : qGuiApp->screens()) if (auto o = KWin::output(s)) {
        auto d = org_kde_kwin_dpms_manager_get(m, o); // os avisos de estado não interessam: qualquer toque já acende a tela
        static const org_kde_kwin_dpms_listener quiet{[](void *, org_kde_kwin_dpms *, uint32_t) {}, [](void *, org_kde_kwin_dpms *, uint32_t) {}, [](void *, org_kde_kwin_dpms *) {}};
        org_kde_kwin_dpms_add_listener(d, &quiet, nullptr);
        org_kde_kwin_dpms_set(d, on ? ORG_KDE_KWIN_DPMS_MODE_ON : ORG_KDE_KWIN_DPMS_MODE_OFF); org_kde_kwin_dpms_release(d);
    }
}

QVariantList Power::holders() const { QVariantList r; for (const auto &h : all) if (h.sleep) r << QVariantMap{{u"app"_s, h.app}, {u"reason"_s, h.reason}, {u"screen"_s, h.screen}}; return r; }
QVariantList Power::unsaved() const { QVariantList r; for (const auto &h : all) if (h.leave) r << QVariantMap{{u"app"_s, h.app}, {u"reason"_s, h.reason}}; return r; }
bool Power::keepScreen() const { return std::any_of(all.begin(), all.end(), [](const Hold &h) { return h.screen; }); }
bool Power::keepAwake() const { return std::any_of(all.begin(), all.end(), [](const Hold &h) { return h.sleep; }); }
uint Power::add(const Hold &h) { all[++last] = h; if (!h.from.isEmpty()) watch.addWatchedService(h.from); emit changed(); return last; }
void Power::hold(const QString &path, const QString &app, const QString &reason, uint flags) { if (flags & (1 | 4 | 8)) add({app, reason, {}, path, bool(flags & 8), bool(flags & (4 | 8)), bool(flags & 1)}); } // 1: não encerrar a sessão, 4: não suspender, 8: não ficar ocioso
bool Power::release(const QString &path) { const bool did = all.removeIf([&](auto h) { return h->path == path; }); if (did) emit changed(); return did; }

QString Power::introspect(const QString &path) const {
    if (path == AgentPath) return uR"(<interface name="org.kde.Solid.PowerManagement.PolicyAgent">
<method name="AddInhibition"><arg type="u" direction="in"/><arg type="s" direction="in"/><arg type="s" direction="in"/><arg type="u" direction="out"/></method>
<method name="ReleaseInhibition"><arg type="u" direction="in"/></method><method name="HasInhibition"><arg type="u" direction="in"/><arg type="b" direction="out"/></method></interface>)"_s;
    return uR"(<interface name="org.freedesktop.PowerManagement.Inhibit">
<method name="Inhibit"><arg type="s" direction="in"/><arg type="s" direction="in"/><arg type="u" direction="out"/></method>
<method name="UnInhibit"><arg type="u" direction="in"/></method><method name="HasInhibit"><arg type="b" direction="out"/></method></interface>)"_s;
}
bool Power::handleMessage(const QDBusMessage &m, const QDBusConnection &bus) {
    const auto what = m.member(); const auto a = m.arguments();
    if (m.interface() != Agent && m.interface() != OldInhibit) return false;
    if (what == u"AddInhibition" && a.size() == 3) return bus.send(m.createReply(add({a[1].toString(), a[2].toString(), m.service(), {}, bool(a[0].toUInt() & 4), true}))); // 4: mexer na tela
    if (what == u"Inhibit" && a.size() == 2) return bus.send(m.createReply(add({a[0].toString(), a[1].toString(), m.service(), {}, false, true})));
    if (what == u"ReleaseInhibition" || what == u"UnInhibit") { const auto h = all.constFind(a.value(0).toUInt()); if (h != all.cend() && h->from == m.service()) { all.erase(h); emit changed(); } return bus.send(m.createReply()); }
    if (what == u"HasInhibition") return bus.send(m.createReply(a.value(0).toUInt() & 4 ? keepScreen() : keepAwake()));
    if (what == u"HasInhibit") return bus.send(m.createReply(keepAwake()));
    return false;
}
