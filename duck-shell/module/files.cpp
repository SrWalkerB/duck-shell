#include "files.h"
#include "lang.h"
#include <QClipboard>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImageReader>
#include <QMimeData>
#include <QMimeDatabase>
#include <QStandardPaths>
#include <QThreadPool>
#include <algorithm>
#include <dirent.h>
#include <fcntl.h>
#include <filesystem>
#include <malloc.h>
#include <sys/stat.h>
using namespace Qt::StringLiterals;
namespace fs = std::filesystem;
static QString where(QStandardPaths::StandardLocation l) { return QStandardPaths::writableLocation(l); }
static bool there(const QString &p) { const QFileInfo i(p); return i.exists() || i.isSymLink(); }
static QString freeName(const QString &dir, const QString &n) {
    if (!there(dir + '/' + n)) return n;
    const int dot = n.lastIndexOf('.'); const auto base = dot > 0 ? n.left(dot) : n, end = dot > 0 ? n.mid(dot) : QString();
    for (int i = 2;; i++) if (const auto t = base + ' ' + QString::number(i) + end; !there(dir + '/' + t)) return t;
}

Folder::Folder() {
    soon.setSingleShot(true); soon.setInterval(60); connect(&soon, &QTimer::timeout, this, &Folder::refresh);
    connect(&watch, &QFileSystemWatcher::directoryChanged, this, [this] { soon.start(); });
}
void Folder::setPath(const QString &p) {
    if (p == path) return;
    if (!watch.directories().isEmpty()) watch.removePaths(watch.directories());
    path = p; if (!p.isEmpty()) { QDir().mkpath(p); watch.addPath(p); } refresh();
}
void Folder::refresh() {
    static const QMimeDatabase db; QVariantList l;
    const auto all = path.isEmpty() ? QFileInfoList{} : QDir(path).entryInfoList(QDir::AllEntries | QDir::NoDotAndDotDot | QDir::System, QDir::Name | QDir::LocaleAware | QDir::DirsFirst);
    for (const auto &i : all) {
        const auto m = db.mimeTypeForFile(i); const bool d = i.isDir();
        l << QVariantMap{{"name", i.fileName()}, {"path", i.filePath()}, {"folder", d}, {"icon", d ? u"folder"_s : m.iconName()}, {"plain", d ? u"folder"_s : m.genericIconName()}, {"type", d ? QString() : m.name()}, {"image", !d && m.name().startsWith(u"image/") && i.size() < 40000000}};
    }
    if (!path.isEmpty() && watch.directories().isEmpty()) watch.addPath(path);
    if (l != entries || l.isEmpty()) { entries = l; emit changed(); }
}

Files *Files::create(QQmlEngine *, QJSEngine *) { static auto one = new Files; QJSEngine::setObjectOwnership(one, QJSEngine::CppOwnership); return one; }
QString Files::desktop() const { return where(QStandardPaths::DesktopLocation); }
QString Files::place(const QString &w) const { return where(w == u"documents" ? QStandardPaths::DocumentsLocation : w == u"downloads" ? QStandardPaths::DownloadLocation : w == u"pictures" ? QStandardPaths::PicturesLocation : QStandardPaths::HomeLocation); }
QString Files::make(const QString &dir, bool folder) {
    const auto n = freeName(dir, folder ? say("Nova pasta") : say("Novo arquivo.txt")); QFile f(dir + '/' + n);
    if (folder ? QDir(dir).mkdir(n) : f.open(QFile::NewOnly)) return n;
    emit failed(say("Não dá para criar nada nesta pasta.")); return {};
}
QString Files::rename(const QString &path, const QString &to) {
    const QFileInfo i(path); const auto n = to.trimmed(); if (n == i.fileName()) return {};
    if (n.isEmpty()) return say("Escreva um nome");
    if (n.contains('/') || n == u"." || n == u"..") return say("O nome não pode ter /");
    if (n.toUtf8().size() > 255) return say("O nome é comprido demais");
    const auto dest = i.path() + '/' + n;
    // RENAME_NOREPLACE: mesmo que outro app crie o arquivo neste instante, nada é escrito por cima.
    if (!renameat2(AT_FDCWD, QFile::encodeName(path), AT_FDCWD, QFile::encodeName(dest), RENAME_NOREPLACE)) return {};
    return errno == EEXIST ? say("Já existe um item com esse nome aqui") : say("Não deu para renomear");
}
void Files::trash(const QStringList &paths) { int bad = 0; for (const auto &p : paths) bad += !QFile::moveToTrash(p); if (bad) emit failed(bad > 1 ? say("%1 itens não foram para a lixeira.").arg(bad) : say("O item não foi para a lixeira.")); }

// ---- copiar, colar e mover
void Files::copy(const QStringList &paths, bool cut) {
    QList<QUrl> urls; QByteArray gnome = cut ? "cut" : "copy"; for (const auto &p : paths) { urls << QUrl::fromLocalFile(p); gnome += '\n' + urls.last().toEncoded(); }
    auto m = new QMimeData; m->setUrls(urls); m->setText(paths.join('\n')); m->setData(u"x-special/gnome-copied-files"_s, gnome); m->setData(u"application/x-kde-cutselection"_s, cut ? "1" : "0");
    QGuiApplication::clipboard()->setMimeData(m); cutting = cut ? paths : QStringList(); emit cutChanged();
}
void Files::copyText(const QString &t) { QGuiApplication::clipboard()->setText(t); }
QStringList Files::cut() const { return cutting; }
static bool copied(QStringList &paths, bool &cut) {
    const auto m = QGuiApplication::clipboard()->mimeData(); if (!m) return false; const auto g = m->data(u"x-special/gnome-copied-files"_s);
    cut = g.startsWith("cut") || m->data(u"application/x-kde-cutselection"_s) == "1";
    QList<QUrl> urls = m->urls(); if (!g.isEmpty()) { urls.clear(); const auto l = g.split('\n'); for (int i = 1; i < l.size(); i++) if (!l[i].trimmed().isEmpty()) urls << QUrl::fromEncoded(l[i].trimmed()); }
    for (const auto &u : urls) if (u.isLocalFile()) paths << u.toLocalFile();
    return !paths.isEmpty();
}
bool Files::canPaste() const { QStringList p; bool c; return copied(p, c); }
void Files::paste(const QString &dir) {
    QStringList p; bool cut = false; if (!copied(p, cut)) return;
    send(p, dir, cut, !cut); if (cut) { QGuiApplication::clipboard()->clear(); cutting.clear(); emit cutChanged(); }
}
bool Files::sameDisk(const QList<QUrl> &urls, const QString &dir) const {
    struct stat a, b; if (stat(QFile::encodeName(dir), &b)) return false;
    return std::all_of(urls.begin(), urls.end(), [&](const QUrl &u) { return u.isLocalFile() && !lstat(QFile::encodeName(u.toLocalFile()), &a) && a.st_dev == b.st_dev; });
}
void Files::put(const QList<QUrl> &urls, const QString &dir, bool move) { QStringList p; for (const auto &u : urls) if (u.isLocalFile()) p << u.toLocalFile(); send(p, dir, move, !move); }
void Files::send(const QStringList &from, const QString &dir, bool move, bool other) {
    QThreadPool::globalInstance()->start([=, this] {
        QStringList names, why; const auto to = QFileInfo(dir).canonicalFilePath();
        for (auto p : from) {
            while (p.size() > 1 && p.endsWith('/')) p.chop(1);
            const QFileInfo i(p); const auto n = i.fileName(); const bool folder = i.isDir() && !i.isSymLink();
            if (!there(p)) { why << say("\"%1\" não existe mais.").arg(n); continue; }
            if (folder && (to + '/').startsWith(i.canonicalFilePath() + '/')) { why << say("Uma pasta não cabe dentro dela mesma."); continue; }
            if (move && QFileInfo(i.path()).canonicalFilePath() == to) { names << n; continue; }
            if (!other && there(to + '/' + n)) { why << say("Já existe \"%1\" nesta pasta. Nada foi trocado.").arg(n); continue; }
            const auto name = freeName(to, n), dest = to + '/' + name; std::error_code e; const fs::path a = p.toStdU16String(), b = dest.toStdU16String();
            if (move && !renameat2(AT_FDCWD, QFile::encodeName(p), AT_FDCWD, QFile::encodeName(dest), RENAME_NOREPLACE)) { names << name; continue; }
            fs::copy(a, b, fs::copy_options::recursive | fs::copy_options::copy_symlinks, e);
            if (e) { std::error_code x; fs::remove_all(b, x); why << say(move ? "Não deu para mover \"%1\"." : "Não deu para copiar \"%1\".").arg(n); continue; } // tira só a cópia incompleta que acabamos de criar
            if (move) fs::remove_all(a, e); // outro disco: só apaga a origem depois de copiar tudo
            names << name;
        }
        QMetaObject::invokeMethod(this, [=, this] { if (!names.isEmpty()) emit done(names, dir); if (!why.isEmpty()) emit failed(why.first()); });
    });
}

// ---- busca
struct Files::Index { struct Entry { uint dir; bool folder; QString name, plain; }; QStringList dirs; QList<Entry> files; };
static QString plain(const QString &s) {
    if (std::all_of(s.begin(), s.end(), [](QChar c) { return c.unicode() < 128; })) return s.toLower();
    QString r; for (auto c : s.normalized(QString::NormalizationForm_D)) if (c.category() != QChar::Mark_NonSpacing) r += c.toLower(); return r;
}
void Files::index() {
    const int me = ++round;
    QThreadPool::globalInstance()->start([this, me, home = QDir::homePath()] {
        auto x = std::make_shared<Index>(); x->dirs << home; QList<int> depth{0};
        for (int d = 0; d < x->dirs.size() && x->files.size() < 200000; d++) {
            auto h = opendir(QFile::encodeName(x->dirs[d])); if (!h) continue;
            while (auto e = readdir(h)) {
                if (e->d_name[0] == '.' || !strcmp(e->d_name, "node_modules") || !strcmp(e->d_name, "__pycache__")) continue;
                const auto n = QFile::decodeName(e->d_name); const bool folder = e->d_type == DT_DIR;
                x->files << Index::Entry{uint(d), folder, n, plain(n)};
                if (folder && depth[d] < 8) { x->dirs << x->dirs[d] + '/' + n; depth << depth[d] + 1; }
            }
            closedir(h);
        }
        QMetaObject::invokeMethod(this, [this, me, x] { if (me == round) { all = x; indexed = true; emit indexedChanged(); } });
    });
}
void Files::forget() { round++; all.reset(); indexed = false; emit indexedChanged(); QTimer::singleShot(300, this, [] { malloc_trim(0); }); }
QVariantList Files::find(const QString &text, int max) const {
    const auto q = plain(text.trimmed()); if (!all || q.size() < 2) return {};
    struct Hit { int rank; const Index::Entry *e; }; QList<Hit> hits;
    for (const auto &e : all->files) {
        const auto at = e.plain.indexOf(q); if (at < 0) continue;
        hits << Hit{(at == 0 ? 0 : !e.plain[at - 1].isLetterOrNumber() ? 100 : 200) + int(std::count(all->dirs[e.dir].begin(), all->dirs[e.dir].end(), '/')) * 4 + int(std::min<qsizetype>(e.name.size(), 60)) / 6, &e};
        if (hits.size() > 4000) break;
    }
    max = std::min<int>(max, hits.size()); std::partial_sort(hits.begin(), hits.begin() + max, hits.end(), [](auto &a, auto &b) { return a.rank < b.rank; });
    static const QMimeDatabase db; QVariantList l; const auto home = QDir::homePath();
    for (int i = 0; i < max; i++) { auto e = hits[i].e; auto d = all->dirs[e->dir]; const auto p = d + '/' + e->name; const auto m = db.mimeTypeForFile(e->name, QMimeDatabase::MatchExtension); l << QVariantMap{{"name", e->name}, {"path", p}, {"dir", d == home ? u"Pasta pessoal"_s : d.mid(home.size() + 1)}, {"rank", hits[i].rank}, {"icon", e->folder ? u"folder"_s : m.iconName()}, {"plain", e->folder ? u"folder"_s : m.genericIconName()}}; }
    return l;
}

// ---- papel de parede
QStringList Files::pictures() const {
    QStringList l, kinds; const auto can = QImageReader::supportedImageFormats();
    for (const char *k : {"jpg", "jpeg", "png", "webp", "jxl", "avif"}) if (can.contains(k)) kinds << u"*."_s + QLatin1StringView(k); // só o que este sistema sabe abrir
    for (const auto &i : QDir(place(u"pictures"_s)).entryInfoList(kinds, QDir::Files, QDir::Time)) if (l.size() < 16) l << i.filePath();
    QDirIterator sys(u"/usr/share/backgrounds"_s, kinds, QDir::Files, QDirIterator::Subdirectories); for (int n = 0; sys.hasNext() && n < 12; n++) l << sys.next();
    return l;
}
void Files::choosePicture() {
    auto bus = QDBusConnection::sessionBus(); const auto token = u"duck%1"_s.arg(QDateTime::currentMSecsSinceEpoch());
    const auto path = u"/org/freedesktop/portal/desktop/request/"_s + bus.baseService().mid(1).replace('.', '_') + '/' + token;
    bus.connect(u"org.freedesktop.portal.Desktop"_s, path, u"org.freedesktop.portal.Request"_s, u"Response"_s, this, SLOT(answered(uint,QVariantMap)));
    auto m = QDBusMessage::createMethodCall(u"org.freedesktop.portal.Desktop"_s, u"/org/freedesktop/portal/desktop"_s, u"org.freedesktop.portal.FileChooser"_s, u"OpenFile"_s);
    m << QString() << u"Escolher papel de parede"_s << QVariantMap{{"handle_token", token}, {"accept_label", u"Usar"_s}}; bus.asyncCall(m);
}
void Files::answered(uint code, const QVariantMap &r) {
    const auto u = r.value(u"uris"_s).toStringList(); if (code || u.isEmpty()) return;
    const auto p = QUrl(u.first()).toLocalFile(); static const QMimeDatabase db;
    if (!db.mimeTypeForFile(p).name().startsWith(u"image/")) emit failed(say("Este arquivo não é uma imagem."));
    else if (!QImageReader(p).canRead()) emit failed(u"Falta no sistema o suporte a imagens .%1."_s.arg(QFileInfo(p).suffix().toLower()));
    else emit picked(p);
}
