#include "shot.h"
#include "lang.h"
#include <QBuffer>
#include <QClipboard>
#include <QDBusConnection>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDBusUnixFileDescriptor>
#include <QDateTime>
#include <QDir>
#include <QGuiApplication>
#include <QImageWriter>
#include <QMimeData>
#include <QQuickWindow>
#include <QSGSimpleTextureNode>
#include <QScreen>
#include <QStandardPaths>
#include <QThreadPool>
#include <fcntl.h>
#include <functional>
#include <poll.h>
#include <unistd.h>
using namespace Qt::StringLiterals;

// Pede uma imagem ao KWin e lê os pixels fora da linha principal. "done" volta na linha principal, com imagem vazia se falhou.
static void grab(QObject *owner, const QString &method, QVariantList args, std::function<void(QImage)> done) {
    int p[2]; if (pipe2(p, O_CLOEXEC)) return done({});
    auto m = QDBusMessage::createMethodCall(u"org.kde.KWin.ScreenShot2"_s, u"/org/kde/KWin/ScreenShot2"_s, u"org.kde.KWin.ScreenShot2"_s, method);
    args << QVariantMap{{u"native-resolution"_s, true}, {u"include-decoration"_s, true}, {u"include-shadow"_s, true}, {u"hide-caller-windows"_s, false}} << QVariant::fromValue(QDBusUnixFileDescriptor(p[1]));
    close(p[1]); m.setArguments(args);
    auto w = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(m, 8000), owner);
    QObject::connect(w, &QDBusPendingCallWatcher::finished, owner, [=, fd = p[0]] {
        const QDBusPendingReply<QVariantMap> r = *w; w->deleteLater();
        if (r.isError()) { qWarning() << "Duck: o KWin recusou o print:" << r.error().message(); close(fd); return done({}); }
        const auto i = r.value(); const int W = i[u"width"_s].toInt(), H = i[u"height"_s].toInt(), stride = i[u"stride"_s].toInt(), format = i[u"format"_s].toInt(); const double scale = i.value(u"scale"_s, 1).toDouble();
        QThreadPool::globalInstance()->start([=] {
            QImage img(W, H, QImage::Format(format)); bool ok = !img.isNull() && img.bytesPerLine() <= stride;
            QByteArray line(stride, 0);
            for (int y = 0; ok && y < H; y++) {
                for (int at = 0; ok && at < stride;) { pollfd f{fd, POLLIN, 0}; const auto n = poll(&f, 1, 5000) > 0 ? read(fd, line.data() + at, stride - at) : 0; ok = n > 0; at += n; }
                if (ok) memcpy(img.scanLine(y), line.constData(), img.bytesPerLine());
            }
            close(fd); img.setDevicePixelRatio(scale > 0 ? scale : 1); if (!ok) img = {};
            QMetaObject::invokeMethod(owner, [=] { done(img); });
        });
    });
}

static const auto Bus = u"org.freedesktop.Notifications"_s;
void Shot::tell(const QString &title, const QString &body, const QString &file) {
    auto m = QDBusMessage::createMethodCall(Bus, u"/org/freedesktop/Notifications"_s, Bus, u"Notify"_s);
    m << u"Duck Shell"_s << 0u << u"camera-photo"_s << title << body << QStringList{u"default"_s, say("Abrir"), u"open"_s, say("Abrir"), u"folder"_s, say("Mostrar na pasta")} << QVariantMap{{u"image-path"_s, file}, {u"transient"_s, true}} << 7000;
    auto w = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(m), this);
    connect(w, &QDBusPendingCallWatcher::finished, this, [this, w, file] { const QDBusPendingReply<uint> r = *w; w->deleteLater(); if (!r.isError()) told[r.value()] = file; });
}
void Shot::acted(uint id, const QString &action) { if (told.contains(id)) emit asked(action == u"folder" ? action : u"open"_s, told.take(id)); }
Shot *Shot::create(QQmlEngine *, QJSEngine *) {
    static Shot *one = nullptr;
    if (!one) { one = new Shot; QDBusConnection::sessionBus().connect(QString(), u"/org/freedesktop/Notifications"_s, Bus, u"ActionInvoked"_s, one, SLOT(acted(uint,QString))); }
    QJSEngine::setObjectOwnership(one, QJSEngine::CppOwnership); return one;
}
void Shot::take() {
    if (left) return;
    clear(); const auto all = qGuiApp->screens(); left = all.size();
    for (auto s : all) grab(this, u"CaptureScreen"_s, {s->name()}, [this, n = s->name()](const QImage &img) {
        if (!img.isNull()) images[n] = img;
        if (--left) return;
        if (images.isEmpty()) return emit failed(say("O KWin não entregou a imagem da tela."));
        ready = true; emit readyChanged();
    });
}
void Shot::clear() { images.clear(); if (std::exchange(ready, false)) emit readyChanged(); }
void Shot::save(const QString &screen, const QRectF &a) {
    auto img = images.value(screen); if (img.isNull()) return emit failed(say("A imagem da tela não chegou."));
    const auto d = img.devicePixelRatio();
    if (!a.isEmpty()) img = img.copy(QRectF(a.x() * d, a.y() * d, a.width() * d, a.height() * d).toRect().intersected(img.rect()));
    store(img);
}
void Shot::saveWindow(const QString &uuid) { grab(this, u"CaptureWindow"_s, {uuid}, [this](const QImage &img) { img.isNull() ? emit failed(say("Esta janela não deixou tirar o print.")) : store(img); }); }
void Shot::store(const QImage &img) {
    QThreadPool::globalInstance()->start([this, img] {
        QByteArray png; QBuffer b(&png); QImageWriter w(&b, "png"); w.setCompression(60); w.write(img);
        QDir dir(QStandardPaths::writableLocation(QStandardPaths::PicturesLocation) + '/' + say("Capturas de tela")); dir.mkpath(u"."_s);
        const auto base = say("Captura") + ' ' + QDateTime::currentDateTime().toString(u"yyyy-MM-dd HH-mm-ss"_s); auto name = base;
        for (int i = 2; dir.exists(name + u".png"_s); i++) name = base + u" (%1)"_s.arg(i);
        QFile f(dir.filePath(name + u".png"_s)); const bool ok = f.open(QFile::WriteOnly) && f.write(png) == png.size();
        QMetaObject::invokeMethod(this, [this, png, ok, path = f.fileName()] {
            auto m = new QMimeData; m->setData(u"image/png"_s, png); QGuiApplication::clipboard()->setMimeData(m);
            ok ? emit saved(path) : emit failed(say("Copiado, mas não deu para salvar em Imagens."));
        });
    });
}

QSGNode *ShotView::updatePaintNode(QSGNode *old, UpdatePaintNodeData *) {
    const auto shot = Shot::create(nullptr, nullptr);
    auto n = static_cast<QSGSimpleTextureNode *>(old); const auto img = shot->images.value(screen);
    if (img.isNull()) { if (n) return n; return nullptr; }
    if (!n) { n = new QSGSimpleTextureNode; n->setOwnsTexture(true); n->setTexture(window()->createTextureFromImage(img, QQuickWindow::TextureIsOpaque)); }
    n->setRect(boundingRect()); return n;
}
