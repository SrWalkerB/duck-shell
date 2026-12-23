#pragma once
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusServiceWatcher>
#include <QDBusVirtualObject>
#include <QMap>
#include <QObject>
#include <QQmlEngine>
#include <QVariantList>

// Apagar as telas e saber quem pediu para o computador continuar acordado (filme, chamada, download) ou para não encerrar agora (arquivo sem salvar).
// Os apps pedem por caminhos diferentes; todos chegam aqui: ScreenSaver (o KWin repassa), PowerManagement e o portal.
class Power : public QDBusVirtualObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariantList holders READ holders NOTIFY changed) // { app, reason, screen }
    Q_PROPERTY(bool keepScreen READ keepScreen NOTIFY changed)   // alguém quer a tela ligada
    Q_PROPERTY(bool keepAwake READ keepAwake NOTIFY changed)     // alguém não quer que suspenda
    Q_PROPERTY(QVariantList unsaved READ unsaved NOTIFY changed) // { app, reason }: quem perde algo se a sessão acabar agora
public:
    static Power *create(QQmlEngine *, QJSEngine *);
    static Power *one();
    QVariantList holders() const; QVariantList unsaved() const; bool keepScreen() const; bool keepAwake() const;
    Q_INVOKABLE void screens(bool on);
    bool handleMessage(const QDBusMessage &m, const QDBusConnection &bus) override;
    QString introspect(const QString &path) const override;
    void hold(const QString &path, const QString &app, const QString &reason, uint flags); // pedido vindo do portal
    bool release(const QString &path);
signals:
    void changed(); void woke(); // woke: o computador voltou da suspensão
private slots:
    void sleeping(bool before);
private:
    struct Hold { QString app, reason, from, path; bool screen, sleep, leave = false; };
    Power();
    uint add(const Hold &h);
    QMap<uint, Hold> all; uint last = 0; QDBusServiceWatcher watch;
};
