#include "drives.h"
#include "lang.h"
#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusMetaType>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDir>
#include <QFile>
#include <QRegularExpression>
#include <QStorageInfo>
#include <climits>
using namespace Qt::StringLiterals;
Q_DECLARE_METATYPE(Interfaces)
Q_DECLARE_METATYPE(Objects)
static const auto Service = u"org.freedesktop.UDisks2"_s, Root = u"/org/freedesktop/UDisks2"_s, Saver = u"org.freedesktop.ScreenSaver"_s;
static const auto Block = u"org.freedesktop.UDisks2.Block"_s, Fs = u"org.freedesktop.UDisks2.Filesystem"_s, Crypt = u"org.freedesktop.UDisks2.Encrypted"_s, Drive = u"org.freedesktop.UDisks2.Drive"_s;

Drives *Drives::create(QQmlEngine *, QJSEngine *) { static auto one = new Drives; QJSEngine::setObjectOwnership(one, QJSEngine::CppOwnership); return one; }
Drives::Drives() {
    qDBusRegisterMetaType<Interfaces>(); qDBusRegisterMetaType<Objects>();
    // Qualquer novidade no udisks: lê tudo de novo, uma vez só para várias mudanças seguidas.
    soon.setSingleShot(true); soon.setInterval(120);
    connect(&soon, &QTimer::timeout, this, [this] { fetch([this](const Objects &all, bool) { volumes = read(all); show(); }); });
    auto bus = QDBusConnection::systemBus(); const auto om = u"org.freedesktop.DBus.ObjectManager"_s;
    bus.connect(Service, Root, om, u"InterfacesAdded"_s, this, SLOT(stir())); bus.connect(Service, Root, om, u"InterfacesRemoved"_s, this, SLOT(stir()));
    bus.connect(Service, {}, u"org.freedesktop.DBus.Properties"_s, u"PropertiesChanged"_s, this, SLOT(stir()));
    soon.start(); connect(Lang::create(nullptr, nullptr), &Lang::changed, this, &Drives::stir); // os nomes de quem não tem nome
    auto mine = QDBusConnection::sessionBus(); mine.connect(Saver, {}, Saver, u"ActiveChanged"_s, this, SLOT(locked(bool)));
    auto w = new QDBusPendingCallWatcher(mine.asyncCall(QDBusMessage::createMethodCall(Saver, u"/ScreenSaver"_s, Saver, u"GetActive"_s)), this);
    connect(w, &QDBusPendingCallWatcher::finished, this, [this, w] { if (QDBusPendingReply<bool> r = *w; !r.isError()) locked(r.value()); w->deleteLater(); });
}
void Drives::stir() { if (!soon.isActive()) soon.start(); }
void Drives::locked(bool on) { if (on != away) { away = on; emit awayChanged(); } }

void Drives::call(const QString &path, const char *interface, const char *method, const QVariantList &args, std::function<void(const QDBusMessage &)> then) {
    auto m = QDBusMessage::createMethodCall(Service, path, QLatin1StringView(interface), QLatin1StringView(method)); m.setArguments(args);
    auto w = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(m, INT_MAX), this); // sem limite: terminar de gravar num pendrive lento leva minutos
    connect(w, &QDBusPendingCallWatcher::finished, this, [w, then] { then(w->reply()); w->deleteLater(); });
}
void Drives::fetch(std::function<void(const Objects &, bool)> then) {
    call(Root, "org.freedesktop.DBus.ObjectManager", "GetManagedObjects", {}, [then](const QDBusMessage &r) { const bool ok = r.type() == QDBusMessage::ReplyMessage; then(ok ? qdbus_cast<Objects>(r.arguments().value(0)) : Objects(), ok); });
}

static QString sized(qulonglong b) { const double g = b / 1e9; return g < 1 ? u"%1 MB"_s.arg(qRound(b / 1e6)) : g < 1000 ? u"%1 GB"_s.arg(qRound(g)) : u"%1 TB"_s.arg(g / 1000, 0, 'f', 1); }
QList<Drives::Volume> Drives::read(const Objects &all) {
    QList<Volume> l;
    for (auto it = all.begin(); it != all.end(); ++it) {
        const auto b = it->value(Block); const bool enc = it->contains(Crypt);
        if (b.isEmpty() || (!it->contains(Fs) && !enc) || b[u"HintIgnore"_s].toBool() || b[u"IdLabel"_s].toString() == u"cidata") continue; // cidata: a receita de instalação das máquinas virtuais
        const auto from = b[u"CryptoBackingDevice"_s].value<QDBusObjectPath>(); const auto outer = all.value(from).value(Block);
        if ((outer.isEmpty() ? b : outer)[u"HintSystem"_s].toBool()) continue; // o que está dentro de um disco com senha sempre se diz "do sistema"; quem vale é o de fora
        const auto drive = (outer.isEmpty() ? b : outer)[u"Drive"_s].value<QDBusObjectPath>(); const auto d = all.value(drive).value(Drive);
        const auto wire = d[u"ConnectionBus"_s].toString(), media = d[u"Media"_s].toString(); const bool loose = d[u"MediaRemovable"_s].toBool(), optical = d[u"Optical"_s].toBool() || media.startsWith(u"optical");
        if (d.isEmpty() || (!loose && !d[u"Removable"_s].toBool() && wire != u"usb" && wire != u"sdio" && wire != u"ieee1394")) continue;
        const auto uuid = [](const QVariantMap &m) { const auto u = m[u"IdUUID"_s].toString(); return u.isEmpty() ? QString::fromLocal8Bit(m[u"Device"_s].toByteArray().chopped(1)).section('/', -1) : u; };
        Volume v{uuid(b), it.key().path(), drive.path(), {}, {}, outer.isEmpty() ? QString() : uuid(outer), b[u"IdLabel"_s].toString().trimmed(), {}, u"drive-removable-media"_s, b[u"Size"_s].toULongLong(), enc, !b[u"ReadOnly"_s].toBool()};
        if (!v.size) continue;
        if (enc) v.clear = it->value(Crypt)[u"CleartextDevice"_s].value<QDBusObjectPath>().path();
        const auto at = qdbus_cast<QByteArrayList>(it->value(Fs)[u"MountPoints"_s]); if (!at.isEmpty()) v.path = QFile::decodeName(at.first().constData());
        const bool card = media.startsWith(u"flash") || wire == u"sdio";
        v.icon = optical ? u"media-optical"_s : card ? u"media-flash-sd-mmc"_s : loose ? u"drive-removable-media-usb-pendrive"_s : u"drive-harddisk-usb"_s;
        if (optical) v.plain = u"media-optical"_s; else if (!card && !loose) v.plain = u"drive-harddisk"_s;
        if (v.name.isEmpty()) v.name = optical ? say("Disco") : say(card ? "Cartão de %1" : loose ? "Pendrive de %1" : "Disco externo de %1").arg(sized(v.size));
        l << v;
    }
    return l;
}
const Drives::Volume *Drives::find(const QString &id) const { for (const auto &v : volumes) if (v.id == id) return &v; return nullptr; }
void Drives::show() {
    QVariantList l;
    for (const auto &v : volumes) {
        if (v.clear.size() > 1) continue; // já aberto com a senha: aparece só o que há dentro
        l << QVariantMap{{"id", v.id}, {"name", v.name}, {"path", v.path}, {"icon", v.icon}, {"plain", v.plain}, {"size", v.size}, {"locked", v.encrypted}, {"writable", v.writable}, {"busy", busy.contains(v.drive)}, {"from", v.from}, {"drive", v.drive}};
    }
    if (l != list || !ready) { list = l; ready = true; emit changed(); }
}

void Drives::mount(const QString &id) {
    const auto v = find(id); if (!v) return;
    call(v->object, "org.freedesktop.UDisks2.Filesystem", "Mount", {QVariantMap()}, [=, this, object = v->object](const QDBusMessage &r) {
        const bool already = r.errorName().endsWith(u"AlreadyMounted"); if (r.type() == QDBusMessage::ErrorMessage && !already) { qWarning("Duck: %s", qPrintable(r.errorMessage())); emit failed(id, u"mount"_s, {}); return; }
        // Só avisa depois de a lista já ter a pasta nova.
        fetch([=, this](const Objects &all, bool) { volumes = read(all); show(); emit mounted(id, already ? find(id) ? find(id)->path : QString() : r.arguments().value(0).toString()); });
    });
}
void Drives::unlock(const QString &id, const QString &password) {
    const auto v = find(id); if (!v) return;
    call(v->object, "org.freedesktop.UDisks2.Encrypted", "Unlock", {password, QVariantMap()}, [=, this](const QDBusMessage &r) { if (r.type() == QDBusMessage::ErrorMessage) emit failed(id, u"unlock"_s, {}); else { emit unlocked(id); stir(); } });
}

// ---- ejetar
void Drives::eject(const QString &id) { const auto v = find(id); if (!v || busy.contains(v->drive)) return; const auto d = v->drive; busy << d; show(); release(id, d, 0); }
void Drives::release(const QString &id, const QString &drive, int tries) {
    fetch([=, this](const Objects &all, bool ok) {
        const auto l = read(all); const auto stop = [=, this](const QString &what, const QStringList &who) { busy.remove(drive); stir(); show(); if (what.isEmpty()) emit ejected(id); else emit failed(id, what, who); };
        if (!ok || tries > 30) return stop(u"eject"_s, {}); // sem resposta, não dá para afirmar que já pode tirar
        const auto next = [=, this](const QString &path) { return [=, this](const QDBusMessage &r) {
            const auto e = r.type() == QDBusMessage::ErrorMessage ? r.errorName() : QString();
            if (e.endsWith(u"DeviceBusy")) stop(u"busy"_s, users(path)); else if (!e.isEmpty() && !e.endsWith(u"NotMounted")) { qWarning("Duck: %s", qPrintable(r.errorMessage())); stop(u"eject"_s, {}); }
            else QTimer::singleShot(50, this, [=, this] { release(id, drive, tries + 1); });
        }; };
        for (const auto &v : l) if (v.drive == drive && !v.path.isEmpty()) return call(v.object, "org.freedesktop.UDisks2.Filesystem", "Unmount", {QVariantMap()}, next(v.path));
        for (const auto &v : l) if (v.drive == drive && v.clear.size() > 1) return call(v.object, "org.freedesktop.UDisks2.Encrypted", "Lock", {QVariantMap()}, next({}));
        // Daqui em diante já pode tirar. Desligar o aparelho é um cuidado a mais; no leitor de cartões, desligaria o leitor, então só ejeta.
        const auto d = all.value(QDBusObjectPath(drive)).value(Drive); const bool off = d[u"CanPowerOff"_s].toBool() && !d[u"Optical"_s].toBool() && !d[u"Media"_s].toString().startsWith(u"flash");
        if (!off && !d[u"Ejectable"_s].toBool()) return stop({}, {});
        call(drive, "org.freedesktop.UDisks2.Drive", off ? "PowerOff" : "Eject", {QVariantMap()}, [=](const QDBusMessage &) { stop({}, {}); });
    });
}
// Quem tem um arquivo aberto ali: o app, se foi aberto pelo shell, ou o nome do programa.
QStringList Drives::users(const QString &path) {
    QStringList l; if (path.isEmpty()) return l;
    const auto inside = [&](const QString &link) { const auto t = QFile::symLinkTarget(link); return t == path || t.startsWith(path + '/'); };
    static const QRegularExpression number(u"^[0-9]+$"_s), scope(u"/app-duck-(.+?)-[0-9]+\\.scope"_s);
    for (const auto &pid : QDir(u"/proc"_s).entryList(QDir::Dirs)) {
        if (!number.match(pid).hasMatch()) continue; const auto p = u"/proc/"_s + pid;
        bool uses = inside(p + u"/cwd"); if (!uses) for (const auto &f : QDir(p + u"/fd").entryList(QDir::Files | QDir::System | QDir::Dirs | QDir::NoDotAndDotDot)) if (inside(p + u"/fd/" + f)) { uses = true; break; }
        if (!uses) continue;
        const auto text = [&](const QString &f) { QFile h(p + f); return h.open(QFile::ReadOnly) ? QString::fromUtf8(h.readAll()).trimmed() : QString(); };
        const auto m = scope.match(text(u"/cgroup"_s)); const auto who = m.hasMatch() ? m.captured(1) : text(u"/comm"_s); if (!who.isEmpty() && !l.contains(who)) l << who;
    }
    return l;
}
QVariantList Drives::space(const QString &path) const { const QStorageInfo s(path); return {s.isValid() ? s.bytesAvailable() : 0, s.isValid() ? s.bytesTotal() : 0}; }
