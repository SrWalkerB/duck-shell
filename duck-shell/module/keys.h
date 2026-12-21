#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QVariantList>

// Atalhos de teclado que valem em qualquer lugar. Quem escuta o teclado é o KWin; aqui só registramos, lemos e trocamos.
class Keys : public QObject {
    Q_OBJECT
    QML_NAMED_ELEMENT(Shortcuts)
    QML_SINGLETON
public:
    static Keys *create(QQmlEngine *, QJSEngine *);
    Q_INVOKABLE void add(const QString &id, const QString &name, const QStringList &keys); // o que a pessoa já trocou continua valendo
    Q_INVOKABLE void remove(const QString &id);
    Q_INVOKABLE QVariantMap read(const QString &component) const;                         // ação → { name, keys, standard }
    Q_INVOKABLE void set(const QString &component, const QString &id, const QStringList &keys);
    Q_INVOKABLE QVariantMap owner(const QString &key) const;                              // quem já usa esta combinação
    Q_INVOKABLE void listen(bool on);                                                     // enquanto a pessoa escolhe, nenhum atalho dispara
    Q_INVOKABLE QString text(int key, int modifiers) const;                               // vazio enquanto só há teclas como Ctrl
signals:
    void pressed(const QString &id);
private slots:
    void fire(const QString &component, const QString &id, qlonglong);
private:
    Keys();
};
