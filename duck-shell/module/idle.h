#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QQmlParserStatus>
struct ext_idle_notification_v1;

// Avisa quando ninguém mexe no computador há tantos segundos. Quem conta é o KWin, que já desconta os vídeos abertos.
// O Quickshell tem um parecido (IdleMonitor), mas até a versão 0.3.2 ele perde o aviso quando o tempo muda.
class IdleTimer : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)
    Q_PROPERTY(bool running MEMBER running WRITE setRunning NOTIFY changed)
    Q_PROPERTY(double seconds MEMBER seconds WRITE setSeconds NOTIFY changed)
    Q_PROPERTY(bool idle MEMBER idle NOTIFY idleChanged)
public:
    ~IdleTimer() override;
    void setRunning(bool on); void setSeconds(double s);
    Q_INVOKABLE void restart(); // recomeça a contagem do zero
    void set(bool on);
    void classBegin() override {}
    void componentComplete() override { ready = true; restart(); }
signals:
    void changed(); void idleChanged();
private:
    void drop();
    bool running = true, idle = false, ready = false; double seconds = 0; ext_idle_notification_v1 *asked = nullptr;
};
