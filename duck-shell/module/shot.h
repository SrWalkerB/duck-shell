#pragma once
#include <QHash>
#include <QImage>
#include <QQmlEngine>
#include <QQuickItem>

// Print de tela. take() congela todas as telas; depois a pessoa escolhe e save() recorta, copia e grava.
class Shot : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool ready MEMBER ready NOTIFY readyChanged)
public:
    static Shot *create(QQmlEngine *, QJSEngine *);
    Q_INVOKABLE void take();
    Q_INVOKABLE void clear();
    Q_INVOKABLE void save(const QString &screen, const QRectF &area = {}); // sem área: a tela inteira
    Q_INVOKABLE void saveWindow(const QString &uuid);
    Q_INVOKABLE void tell(const QString &title, const QString &body, const QString &file); // aviso com a miniatura e botões para abrir
    QHash<QString, QImage> images; bool ready = false;
private slots:
    void acted(uint id, const QString &action);
signals:
    void asked(const QString &action, const QString &file); // open ou folder
    void readyChanged(); void saved(const QString &path); void failed(const QString &why);
private:
    void store(const QImage &img);
    int left = 0; QHash<uint, QString> told;
};

// Mostra a imagem congelada de uma tela.
class ShotView : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString screen MEMBER screen NOTIFY screenChanged)
public:
    ShotView() { setFlag(ItemHasContents); }
    QString screen;
signals:
    void screenChanged();
protected:
    QSGNode *updatePaintNode(QSGNode *, UpdatePaintNodeData *) override;
};
