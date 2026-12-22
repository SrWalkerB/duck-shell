#pragma once
#include <QCoreApplication>
#include <QHash>
#include <QObject>
#include <QQmlEngine>
#include <QTranslator>
#include <QVariantList>

// O idioma. As frases do shell são escritas em português no código; os outros idiomas vêm de lang/*.json.
// Dá para escolher também um que o shell ainda não fala: ele aparece em inglês, e os outros programas usam o escolhido.
class Lang : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString chosen MEMBER chosen NOTIFY changed) // pt_BR, fr_CA
    Q_PROPERTY(QString now MEMBER now NOTIFY changed)       // o que o shell está falando: pt, en, es
    Q_PROPERTY(QString locale MEMBER locale NOTIFY changed) // para as datas do shell
    Q_PROPERTY(bool apps MEMBER apps NOTIFY changed)        // o sistema já tem as regras do idioma escolhido
    Q_PROPERTY(QString session READ session CONSTANT)       // o idioma com que os outros programas abriram
public:
    static Lang *create(QQmlEngine *, QJSEngine *);
    QString session() const;
    Q_INVOKABLE void use(const QString &wanted, const QUrl &folder); // "" segue o idioma do sistema
    Q_INVOKABLE QVariantList list() const; // { id, name, place, words, ours }; os que o shell fala vêm primeiro
signals:
    void changed();
private:
    struct Words : QTranslator {
        QHash<QByteArray, QString> all;
        bool isEmpty() const override { return all.isEmpty(); }
        QString translate(const char *, const char *text, const char *, int) const override { return all.value(QByteArray::fromRawData(text, qstrlen(text))); }
    };
    bool ours(const QString &code) const;
    Words words; QString dir, chosen = QStringLiteral("pt_BR"), now = QStringLiteral("pt"), locale = chosen; bool apps = true;
};
inline QString say(const char *text) { return QCoreApplication::translate("", text); }
