#pragma once
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusVirtualObject>
#include <QObject>
#include <QQmlEngine>
#include <QVariant>
#include <map>
class QProcess;

// Compartilhar a tela: responde ao portal do sistema (o que navegadores e apps de reunião usam) e pergunta ao shell o que mostrar.
class Share : public QDBusVirtualObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // Pedido esperando a pessoa escolher: { app, screens, windows, multiple }. Vazio quando não há.
    Q_PROPERTY(QVariantMap request READ request NOTIFY requestChanged)
    // Quem está recebendo imagem agora.
    Q_PROPERTY(QStringList active READ active NOTIFY activeChanged)
public:
    static Share *create(QQmlEngine *, QJSEngine *);
    Q_PROPERTY(QString helper MEMBER helper)
    QString helper; // caminho do duck-cast
    QVariantMap request() const; QStringList active() const;
    Q_INVOKABLE void choose(const QStringList &screens, const QStringList &windows);
    Q_INVOKABLE void cancel();
    Q_INVOKABLE void stop(); // para tudo o que está sendo mostrado
    bool handleMessage(const QDBusMessage &m, const QDBusConnection &bus) override;
    QString introspect(const QString &path) const override;
signals:
    void requestChanged(); void activeChanged();
private:
    struct Session { QString app; uint types = 1, pointer = 1; bool multiple = false, live = false; QProcess *cast = nullptr; QStringList from; };
    Share();
    void next(); void finish(uint code, const QVariantMap &results = {}); void end(const QString &path, bool tell); void started(const QString &path);
    std::map<QString, Session> sessions; QList<QDBusMessage> waiting; bool choosing = false; // o primeiro da fila é o que está na tela
};
