#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QVariantList>

// Resolução, taxa e tamanho das telas. O KWin aplica e guarda para a próxima vez.
class Displays : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariantList list READ list NOTIFY changed) // name, model, scale, mode, modes: [{ width, height, hz, best }]
public:
    static Displays *create(QQmlEngine *, QJSEngine *);
    QVariantList list() const;
    Q_INVOKABLE void setMode(const QString &name, int mode);
    Q_INVOKABLE void setScale(const QString &name, double scale);
    Displays();
signals:
    void changed(); void failed(const QString &why);
};
