#pragma once
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QMap>
#include <QObject>
#include <QQmlEngine>
#include <QSet>
#include <QTimer>
#include <QVariantMap>
#include <functional>

using Interfaces = QMap<QString, QVariantMap>;
using Objects = QMap<QDBusObjectPath, Interfaces>;

// Pendrives, cartões, discos externos e CDs, pelo udisks, o serviço de discos que já vem no sistema.
class Drives : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariantList list MEMBER list NOTIFY changed) // { id, name, path, icon, plain, size, locked, writable, busy, from }
    Q_PROPERTY(bool ready MEMBER ready NOTIFY changed)       // já se sabe o que estava conectado desde o começo
    Q_PROPERTY(bool away MEMBER away NOTIFY awayChanged)     // tela bloqueada
public:
    static Drives *create(QQmlEngine *, QJSEngine *);
    Q_INVOKABLE void mount(const QString &id);
    Q_INVOKABLE void unlock(const QString &id, const QString &password);
    Q_INVOKABLE void eject(const QString &id); // termina de gravar, solta todas as partes do aparelho e o desliga
    Q_INVOKABLE QVariantList space(const QString &path) const; // [livre, total], em bytes
signals:
    void changed(); void awayChanged(); void mounted(const QString &id, const QString &path); void unlocked(const QString &id); void ejected(const QString &id);
    void failed(const QString &id, const QString &what, const QStringList &users); // what: mount, unlock, busy ou eject; users: quem ainda usa o aparelho
private slots:
    void stir(); void locked(bool on);
private:
    struct Volume { QString id, object, drive, path, clear, from, name, icon, plain; qulonglong size; bool encrypted, writable; };
    Drives();
    void fetch(std::function<void(const Objects &, bool ok)> then);
    void call(const QString &path, const char *interface, const char *method, const QVariantList &args, std::function<void(const QDBusMessage &)> then);
    static QList<Volume> read(const Objects &all);
    static QStringList users(const QString &path);
    void release(const QString &id, const QString &drive, int tries);
    void show();
    const Volume *find(const QString &id) const;
    QList<Volume> volumes; QSet<QString> busy; QVariantList list; bool ready = false, away = false; QTimer soon;
};
