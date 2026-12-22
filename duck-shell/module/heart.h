#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QTimer>

// Sinal de vida para o systemd. Se a parte que atende a pessoa congelar, os sinais param e o systemd religa o shell.
class Heart : public QObject {
    Q_OBJECT
    QML_ELEMENT
public:
    explicit Heart(QObject *parent = nullptr);
private:
    void beat();
    QTimer timer; QByteArray to;
};
