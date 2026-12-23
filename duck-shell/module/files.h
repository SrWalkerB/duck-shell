#pragma once
#include <QFileSystemWatcher>
#include <QObject>
#include <QQmlEngine>
#include <QTimer>
#include <QUrl>
#include <QVariantList>
#include <memory>

// Uma pasta que se atualiza sozinha quando algo muda nela.
class Folder : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString path MEMBER path WRITE setPath NOTIFY changed)
    Q_PROPERTY(bool light MEMBER light) // só quer saber se há algo dentro: para no primeiro item. Declare antes de path
    Q_PROPERTY(QVariantList entries MEMBER entries NOTIFY changed) // name, path, folder, icon, image, type
public:
    Folder();
    void setPath(const QString &p);
    Q_INVOKABLE void refresh();
    QString path; QVariantList entries; bool light = false;
signals:
    void changed();
private:
    QFileSystemWatcher watch; QTimer soon;
};

// O que se faz com arquivos. Nada aqui apaga ou escreve por cima: nome repetido é recusado e apagar é ir para a lixeira.
class Files : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString desktop READ desktop CONSTANT)
    Q_PROPERTY(bool indexed MEMBER indexed NOTIFY indexedChanged)
    Q_PROPERTY(QVariantList jobs READ jobs NOTIFY jobsChanged) // cópias que já passam de um instante: id, name, count, move, done e total
public:
    static Files *create(QQmlEngine *, QJSEngine *);
    QString desktop() const;
    Q_INVOKABLE QString place(const QString &which) const; // documents, downloads, pictures ou home
    Q_INVOKABLE QString make(const QString &dir, bool folder); // devolve o nome criado
    Q_INVOKABLE QString rename(const QString &path, const QString &name); // devolve o motivo, se recusar
    Q_INVOKABLE void trash(const QStringList &paths);
    Q_INVOKABLE void copy(const QStringList &paths, bool cut); // para a área de transferência, no formato que os outros apps entendem
    Q_INVOKABLE void copyText(const QString &text);
    Q_INVOKABLE bool canPaste() const;
    Q_INVOKABLE void paste(const QString &dir);
    Q_INVOKABLE bool sameDisk(const QList<QUrl> &urls, const QString &dir) const;
    Q_INVOKABLE void put(const QList<QUrl> &urls, const QString &dir, bool move);
    QVariantList jobs() const;
    Q_INVOKABLE void stop(int job);
    // Atalhos (.desktop) rodam um comando. Os do sistema são de confiança; os outros, só depois de a pessoa ver o comando e aceitar.
    Q_INVOKABLE QVariantMap shortcut(const QString &path) const; // path, name, command, id (muda se o conteúdo mudar) e trusted
    Q_INVOKABLE void trust(const QString &id);
    Q_INVOKABLE QStringList cut() const; // recortados e ainda não colados
    // Busca por nome. A lista só existe na memória enquanto a busca está aberta.
    Q_INVOKABLE void index();
    Q_INVOKABLE void forget();
    Q_INVOKABLE QVariantList find(const QString &text, int max) const;
    Q_INVOKABLE QStringList pictures() const; // para o papel de parede
    Q_INVOKABLE void choosePicture();
    bool indexed = false;
signals:
    void failed(const QString &why); void indexedChanged(); void done(const QStringList &names, const QString &dir); void picked(const QString &path); void cutChanged(); void jobsChanged();
private slots:
    void answered(uint code, const QVariantMap &r);
private:
    void send(const QStringList &from, const QString &dir, bool move, bool other); // other: nome repetido vira "nome 2"
    struct Job; QList<std::shared_ptr<Job>> working; QTimer ticking;
    struct Index; std::shared_ptr<Index> all; int round = 0; QStringList cutting;
};
