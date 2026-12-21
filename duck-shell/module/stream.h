#pragma once
#include <QObject>
#include <QQmlEngine>
struct zkde_screencast_stream_unstable_v1;

// Imagem ao vivo de uma janela ou de uma tela, pedida ao KWin. O vídeo só existe enquanto "window" ou "screen" estiver preenchido.
class Stream : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString window MEMBER window WRITE setWindow NOTIFY sourceChanged)
    Q_PROPERTY(QString screen MEMBER screen WRITE setScreen NOTIFY sourceChanged)
    Q_PROPERTY(uint node MEMBER node NOTIFY nodeChanged)
public:
    using QObject::QObject;
    ~Stream() override { stop(); }
    void setWindow(const QString &uuid);
    void setScreen(const QString &name);
    void setNode(uint n) { if (n != node) { node = n; emit nodeChanged(); } }
    void stop();
    QString window, screen; uint node = 0, pointer = 1; zkde_screencast_stream_unstable_v1 *stream = nullptr;
signals:
    void sourceChanged(); void nodeChanged(); void ended(); // ended: o KWin parou ou recusou
private:
    void listen();
};
