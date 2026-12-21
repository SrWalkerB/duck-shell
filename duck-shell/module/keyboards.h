#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QVariantList>

// Os teclados que o sistema conhece, com o nome em português, e quais a pessoa usa. Quem troca é o KWin.
class Keyboards : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
public:
    explicit Keyboards(QObject *parent = nullptr) : QObject(parent) {}
    Q_INVOKABLE QVariantList all() const;     // { code, variant, name }, em ordem alfabética
    Q_INVOKABLE QVariantList current() const; // { code, variant } na ordem escolhida
};
