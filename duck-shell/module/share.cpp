#include "share.h"
#include "power.h"
#include <QDBusArgument>
#include <QDBusMetaType>
#include <QDebug>
#include <QGuiApplication>
#include <QProcess>
#include <QScreen>
#include <algorithm>

using namespace Qt::StringLiterals;
struct Node { uint id; QVariantMap about; };
Q_DECLARE_METATYPE(Node)
QDBusArgument &operator<<(QDBusArgument &a, const Node &n) { a.beginStructure(); a << n.id << n.about; a.endStructure(); return a; }
const QDBusArgument &operator>>(const QDBusArgument &a, Node &n) { a.beginStructure(); a >> n.id >> n.about; a.endStructure(); return a; }

static const QString Cast = u"org.freedesktop.impl.portal.ScreenCast"_s;
static const QVariantMap about{{u"AvailableSourceTypes"_s, 3u}, {u"AvailableCursorModes"_s, 7u}, {u"version"_s, 5u}};

Share *Share::create(QQmlEngine *, QJSEngine *) { static auto one = new Share; QJSEngine::setObjectOwnership(one, QJSEngine::CppOwnership); return one; }
Share::Share() {
    qDBusRegisterMetaType<Node>(); qDBusRegisterMetaType<QList<Node>>();
    auto bus = QDBusConnection::sessionBus();
    if (!bus.registerVirtualObject(u"/org/freedesktop/portal/desktop"_s, this, QDBusConnection::SubPath) || !bus.registerService(u"org.freedesktop.impl.portal.desktop.duck"_s)) qWarning("Duck: outro programa já cuida do compartilhamento de tela");
}
QString Share::introspect(const QString &path) const {
    return path != u"/org/freedesktop/portal/desktop" ? QString() : uR"(<interface name="org.freedesktop.impl.portal.ScreenCast">
<method name="CreateSession"><arg type="o" direction="in"/><arg type="o" direction="in"/><arg type="s" direction="in"/><arg type="a{sv}" direction="in"/><arg type="u" direction="out"/><arg type="a{sv}" direction="out"/></method>
<method name="SelectSources"><arg type="o" direction="in"/><arg type="o" direction="in"/><arg type="s" direction="in"/><arg type="a{sv}" direction="in"/><arg type="u" direction="out"/><arg type="a{sv}" direction="out"/></method>
<method name="Start"><arg type="o" direction="in"/><arg type="o" direction="in"/><arg type="s" direction="in"/><arg type="s" direction="in"/><arg type="a{sv}" direction="in"/><arg type="u" direction="out"/><arg type="a{sv}" direction="out"/></method>
<property name="AvailableSourceTypes" type="u" access="read"/><property name="AvailableCursorModes" type="u" access="read"/><property name="version" type="u" access="read"/></interface>
<interface name="org.freedesktop.impl.portal.Inhibit"><method name="Inhibit"><arg type="o" direction="in"/><arg type="s" direction="in"/><arg type="s" direction="in"/><arg type="u" direction="in"/><arg type="a{sv}" direction="in"/></method></interface>)"_s;
}
static QString text(const QDBusMessage &m, int i) { const auto v = m.arguments().value(i); return v.canConvert<QDBusObjectPath>() ? v.value<QDBusObjectPath>().path() : v.toString(); }

bool Share::handleMessage(const QDBusMessage &m, const QDBusConnection &bus) {
    const auto iface = m.interface(), what = m.member();
    auto answer = [&](uint code) { return bus.send(m.createReply({code, QVariantMap()})); };
    if (iface == u"org.freedesktop.DBus.Properties") {
        if (what == u"GetAll") return bus.send(m.createReply(text(m, 0) == Cast ? about : QVariantMap()));
        if (what == u"Get" && text(m, 0) == Cast && about.contains(text(m, 1))) return bus.send(m.createReply(QVariant::fromValue(QDBusVariant(about.value(text(m, 1))))));
        return false;
    }
    if (what == u"Close" && iface == u"org.freedesktop.impl.portal.Session") {
        if (!waiting.isEmpty() && text(waiting.first(), 1) == m.path()) finish(2);
        end(m.path(), false); return bus.send(m.createReply());
    }
    if (iface == u"org.freedesktop.impl.portal.Inhibit") { // o app pede para o computador não dormir; vale até o Close
        if (what != u"Inhibit") return false;
        Power::one()->hold(text(m, 0), text(m, 1), qdbus_cast<QVariantMap>(m.arguments().value(4)).value(u"reason"_s).toString(), m.arguments().value(3).toUInt());
        return bus.send(m.createReply());
    }
    if (what == u"Close" && iface == u"org.freedesktop.impl.portal.Request") { // o app desistiu antes da escolha
        if (Power::one()->release(m.path())) return bus.send(m.createReply());
        for (int i = 0; i < waiting.size(); i++) if (text(waiting[i], 0) == m.path()) { if (i == 0) cancel(); else waiting.removeAt(i); break; }
        return bus.send(m.createReply());
    }
    if (iface != Cast) return false;
    const auto path = text(m, 1);
    if (what == u"CreateSession") { sessions[path] = {.app = text(m, 2)}; return answer(0); }
    const auto s = sessions.find(path); if (s == sessions.end()) return answer(2);
    if (what == u"SelectSources") {
        const auto o = qdbus_cast<QVariantMap>(m.arguments().value(3));
        s->second.types = o.value(u"types"_s, 1u).toUInt(); s->second.multiple = o.value(u"multiple"_s).toBool(); s->second.pointer = o.value(u"cursor_mode"_s, 1u).toUInt();
        return answer(0);
    }
    if (what != u"Start") return false;
    m.setDelayedReply(true); waiting << m; if (waiting.size() == 1) next();
    return true;
}
void Share::next() {
    // Quem desistiu enquanto esperava a vez não tem mais sessão, e travaria a fila.
    while (!waiting.isEmpty() && !sessions.contains(text(waiting.first(), 1))) QDBusConnection::sessionBus().send(waiting.takeFirst().createReply({2u, QVariantMap()}));
    choosing = !waiting.isEmpty(); emit requestChanged(); }
QVariantMap Share::request() const {
    if (!choosing || waiting.isEmpty()) return {};
    const auto s = sessions.find(text(waiting.first(), 1)); if (s == sessions.end()) return {};
    return {{u"app"_s, s->second.app}, {u"screens"_s, bool(s->second.types & 1)}, {u"windows"_s, bool(s->second.types & 2)}, {u"multiple"_s, s->second.multiple}};
}
void Share::finish(uint code, const QVariantMap &results) {
    if (waiting.isEmpty()) return;
    const auto m = waiting.takeFirst(); QDBusConnection::sessionBus().send(m.createReply({code, results}));
    if (code) end(text(m, 1), false);
    next();
}
void Share::cancel() { finish(1); }
void Share::choose(const QStringList &screens, const QStringList &windows) {
    if (!choosing || waiting.isEmpty()) return;
    const auto path = text(waiting.first(), 1); const auto i = sessions.find(path);
    if (i == sessions.end() || screens.isEmpty() + windows.isEmpty() == 2) return cancel();
    choosing = false; emit requestChanged(); // a janela de escolha some já; a resposta vai quando o vídeo existir
    auto &s = i->second; s.from.clear();
    for (const auto &n : screens) s.from << u"screen:"_s + n;
    for (const auto &w : windows) s.from << u"window:"_s + w;
    s.cast = new QProcess(this); s.cast->setProcessChannelMode(QProcess::ForwardedErrorChannel);
    connect(s.cast, &QProcess::readyReadStandardOutput, this, [this, path] { started(path); });
    connect(s.cast, &QProcess::finished, this, [this, path] { if (!waiting.isEmpty() && text(waiting.first(), 1) == path) finish(2); else end(path, true); });
    connect(s.cast, &QProcess::errorOccurred, this, [this, path](QProcess::ProcessError e) { if (e == QProcess::FailedToStart && !waiting.isEmpty() && text(waiting.first(), 1) == path) finish(2); });
    s.cast->start(helper, QStringList{QString::number(s.pointer)} + s.from);
}
void Share::started(const QString &path) {
    const auto i = sessions.find(path); if (i == sessions.end() || i->second.live || waiting.isEmpty() || !i->second.cast->canReadLine()) return;
    const auto ids = i->second.cast->readLine().simplified().split(' '); QList<Node> nodes;
    for (int n = 0; n < i->second.from.size(); n++) {
        const auto from = i->second.from[n]; QVariantMap a{{u"source_type"_s, from.startsWith(u"window:") ? 2u : 1u}};
        for (auto o : qGuiApp->screens()) if (from == u"screen:"_s + o->name()) { a[u"position"_s] = QVariant::fromValue(o->geometry().topLeft()); a[u"size"_s] = QVariant::fromValue(o->geometry().size()); }
        nodes << Node{ids.value(n).toUInt(), a};
    }
    i->second.live = true; finish(0, {{u"streams"_s, QVariant::fromValue(nodes)}, {u"persist_mode"_s, 0u}}); emit activeChanged();
}
void Share::end(const QString &path, bool tell) {
    const auto i = sessions.find(path); if (i == sessions.end()) return;
    if (auto c = i->second.cast) { c->disconnect(this); connect(c, &QProcess::finished, c, &QObject::deleteLater); c->closeWriteChannel(); }
    sessions.erase(i); emit activeChanged();
    if (tell) QDBusConnection::sessionBus().send(QDBusMessage::createSignal(path, u"org.freedesktop.impl.portal.Session"_s, u"Closed"_s));
}
QStringList Share::active() const { QStringList l; for (const auto &[p, s] : sessions) if (s.live) l << s.app; return l; }
void Share::stop() { QStringList l; for (const auto &[p, s] : sessions) if (s.live) l << p; for (const auto &p : l) end(p, true); }
