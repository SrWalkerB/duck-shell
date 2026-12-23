#pragma once
#include <QObject>
#include <QPointer>
#include <QQuickItem>
#include <QRect>
#include <QQmlEngine>
#include <QStringList>

struct org_kde_plasma_window; struct org_kde_plasma_virtual_desktop;
class WindowList;

// Uma janela aberta.
class Window : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("vem de WindowList")
    Q_PROPERTY(QString uuid MEMBER uuid CONSTANT)
    Q_PROPERTY(QString appId READ app NOTIFY changed)
    Q_PROPERTY(QString title MEMBER title NOTIFY changed)
    Q_PROPERTY(int pid MEMBER pid NOTIFY changed)
    Q_PROPERTY(bool active READ active NOTIFY changed)
    Q_PROPERTY(bool minimized READ minimized NOTIFY changed)
    Q_PROPERTY(bool maximized READ maximized NOTIFY changed)
    Q_PROPERTY(bool fullscreen READ fullscreen NOTIFY changed)
    Q_PROPERTY(bool attention READ attention NOTIFY changed)
    Q_PROPERTY(bool everywhere READ everywhere NOTIFY changed)
    Q_PROPERTY(QStringList desktops MEMBER desktops NOTIFY changed)
    Q_PROPERTY(QRect rect MEMBER rect CONSTANT) // sem aviso de mudança: só o print de tela lê
public:
    Window(WindowList *list, org_kde_plasma_window *h, const QString &uuid);
    ~Window() override;
    QString app() const { return appId.isEmpty() ? resource : appId; }
    bool active() const; bool minimized() const; bool maximized() const; bool fullscreen() const; bool attention() const; bool everywhere() const;
    bool listed() const; // aparece na dock: já se apresentou, não pediu para ficar de fora e não é a caixa de outra janela
    Q_INVOKABLE void activate();
    Q_INVOKABLE void minimize(bool on);
    Q_INVOKABLE void maximize(bool on);
    Q_INVOKABLE void close();
    Q_INVOKABLE void moveTo(const QString &desktop);
    // Para onde a janela encolhe ao minimizar.
    Q_INVOKABLE void setIcon(QQuickItem *item);

    WindowList *list; org_kde_plasma_window *h; QPointer<Window> parentWindow;
    QString uuid, appId, resource, title; QStringList desktops; QRect rect; int pid = 0; uint state = 0; bool ready = false;
signals:
    void changed();
private:
    void set(uint flag, bool on);
};

// Uma só para o shell inteiro; continua a mesma quando o Quickshell recarrega os arquivos.
class WindowList : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QList<Window *> windows READ windows NOTIFY windowsChanged)
    Q_PROPERTY(int killer MEMBER killer NOTIFY killerChanged) // processo do KWin que pergunta se encerra um app travado; 0 quando não há
    Q_PROPERTY(QStringList desktops MEMBER desktops NOTIFY desktopsChanged)
    Q_PROPERTY(QString desktop MEMBER desktop NOTIFY desktopChanged)
    Q_PROPERTY(bool showingDesktop MEMBER showing WRITE showDesktop NOTIFY showingChanged)
public:
    int killer = 0;
    static WindowList *create(QQmlEngine *, QJSEngine *);
    QList<Window *> windows() const;
    Q_INVOKABLE void goDesktop(const QString &id);
    Q_INVOKABLE Window *at(const QPointF &p) const; // a janela de cima neste ponto da tela
    void showDesktop(bool on);
    void settle(); // decide qual é a área em uso
    void update(); // refaz a lista uma vez só, depois que o KWin terminar de falar

    QList<Window *> all; QStringList desktops; QHash<QString, org_kde_plasma_virtual_desktop *> handles; QStringList stack; QString desktop, activated; QHash<QString, QString> shown; bool showing = false; // shown: tela → área que ela mostra
signals:
    void killerChanged();
    void windowsChanged(); void desktopsChanged(); void desktopChanged(); void showingChanged();
private:
    WindowList();
    bool pending = false; QList<Window *> last;
};
