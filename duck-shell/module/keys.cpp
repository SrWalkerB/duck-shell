#include "keys.h"
#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QKeySequence>
using namespace Qt::StringLiterals;
static const auto Me = u"duck-shell"_s;

static QDBusMessage call(const QString &method, const QVariantList &args, const QString &path = u"/kglobalaccel"_s, const QString &iface = u"org.kde.KGlobalAccel"_s) {
    auto m = QDBusMessage::createMethodCall(u"org.kde.kglobalaccel"_s, path, iface, method); m.setArguments(args); return m;
}
static QDBusMessage ask(const QDBusMessage &m) { return QDBusConnection::sessionBus().call(m, QDBus::Block, 1500); }
static QVariant codes(const QStringList &keys) {
    QList<int> l; for (const auto &k : keys) if (const auto s = QKeySequence::fromString(k, QKeySequence::PortableText); !s.isEmpty()) l << s[0].toCombined();
    return QVariant::fromValue(l);
}
static QStringList names(const QList<int> &l) { QStringList r; for (int k : l) if (k) r << QKeySequence(k).toString(QKeySequence::PortableText); return r; }

Keys *Keys::create(QQmlEngine *, QJSEngine *) { static auto one = new Keys; QJSEngine::setObjectOwnership(one, QJSEngine::CppOwnership); return one; }
Keys::Keys() { QDBusConnection::sessionBus().connect(u"org.kde.kglobalaccel"_s, QString(), u"org.kde.kglobalaccel.Component"_s, u"globalShortcutPressed"_s, this, SLOT(fire(QString,QString,qlonglong))); listen(false); } // se o shell caiu enquanto gravava um atalho, os do KWin ficaram desligados
void Keys::fire(const QString &c, const QString &id, qlonglong) { if (c == Me) emit pressed(id); }
void Keys::add(const QString &id, const QString &name, const QStringList &keys) {
    auto bus = QDBusConnection::sessionBus(); const QStringList who{Me, id, u"Duck Shell"_s, name};
    bus.asyncCall(call(u"doRegister"_s, {who}));
    bus.asyncCall(call(u"setShortcut"_s, {who, codes(keys), 8u})); // 8: este é o padrão
    bus.asyncCall(call(u"setShortcut"_s, {who, codes(keys), 2u})); // 2: está em uso; o KWin devolve a escolha guardada
}
void Keys::remove(const QString &id) { QDBusConnection::sessionBus().asyncCall(call(u"unregister"_s, {Me, id})); }
static void entry(const QDBusArgument &a, QStringList &s, QList<int> &keys, QList<int> &standard) {
    a.beginStructure(); for (int i = 0; i < 6; i++) { QString t; a >> t; s << t; } a >> keys >> standard; a.endStructure();
}
QVariantMap Keys::read(const QString &component) const {
    QVariantMap out; const auto path = ask(call(u"getComponent"_s, {component})).arguments().value(0).value<QDBusObjectPath>().path(); if (path.isEmpty()) return out;
    const auto r = ask(call(u"allShortcutInfos"_s, {}, path, u"org.kde.kglobalaccel.Component"_s)); if (r.type() != QDBusMessage::ReplyMessage) return out;
    const auto a = r.arguments().value(0).value<QDBusArgument>(); a.beginArray();
    while (!a.atEnd()) { QStringList s; QList<int> k, d; entry(a, s, k, d); out[s[0]] = QVariantMap{{u"name"_s, s[1]}, {u"keys"_s, names(k)}, {u"standard"_s, names(d)}}; }
    a.endArray(); return out;
}
QVariantMap Keys::owner(const QString &key) const {
    const auto s = QKeySequence::fromString(key, QKeySequence::PortableText); if (s.isEmpty()) return {};
    const auto r = ask(call(u"getGlobalShortcutsByKey"_s, {s[0].toCombined()})); if (r.type() != QDBusMessage::ReplyMessage) return {};
    const auto a = r.arguments().value(0).value<QDBusArgument>(); a.beginArray(); QVariantMap out;
    if (!a.atEnd()) { QStringList t; QList<int> k, d; entry(a, t, k, d); out = {{u"action"_s, t[0]}, {u"name"_s, t[1]}, {u"component"_s, t[2]}, {u"keys"_s, names(k)}}; }
    a.endArray(); return out;
}
void Keys::set(const QString &component, const QString &id, const QStringList &keys) { ask(call(u"setForeignShortcut"_s, {QStringList{component, id, QString(), QString()}, codes(keys)})); }
void Keys::listen(bool on) { QDBusConnection::sessionBus().asyncCall(call(u"blockGlobalShortcuts"_s, {on})); }
QString Keys::text(int key, int mods) const {
    if (key == Qt::Key_Control || key == Qt::Key_Shift || key == Qt::Key_Alt || key == Qt::Key_AltGr || key == Qt::Key_Meta || key == Qt::Key_Super_L || key == Qt::Key_Super_R || !key || key == Qt::Key_unknown) return {};
    if (key == Qt::Key_Backtab) { key = Qt::Key_Tab; mods |= Qt::ShiftModifier; }
    return QKeySequence(QKeyCombination(Qt::KeyboardModifiers(mods & ~Qt::KeypadModifier), Qt::Key(key))).toString(QKeySequence::PortableText);
}
