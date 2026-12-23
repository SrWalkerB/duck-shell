#include "files.h"
#include "copy.h"
#include "lang.h"
#include <QClipboard>
#include <QCryptographicHash>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDir>
#include <QDirIterator>
#include <QElapsedTimer>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImageReader>
#include <QMimeData>
#include <QMimeDatabase>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QThreadPool>
#include <QUuid>
#include <algorithm>
#include <dirent.h>
#include <fcntl.h>
#include <filesystem>
#include <malloc.h>
#include <sys/stat.h>
#include <unistd.h>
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
    if (light) { if (QDirIterator it(path, QDir::AllEntries | QDir::NoDotAndDotDot | QDir::System | QDir::Hidden); it.hasNext()) l << QVariantMap{{"path", it.next()}}; }
    const auto all = light || path.isEmpty() ? QFileInfoList{} : QDir(path).entryInfoList(QDir::AllEntries | QDir::NoDotAndDotDot | QDir::System, QDir::Name | QDir::LocaleAware | QDir::DirsFirst);
    for (const auto &i : all) {
        const auto m = db.mimeTypeForFile(i); const bool d = i.isDir();
        l << QVariantMap{{"name", i.fileName()}, {"path", i.filePath()}, {"folder", d}, {"icon", d ? u"folder"_s : m.iconName()}, {"plain", d ? u"folder"_s : m.genericIconName()}, {"type", d ? QString() : m.name()}, {"image", !d && m.name().startsWith(u"image/") && i.size() < 40000000}};
    }
    if (!path.isEmpty() && watch.directories().isEmpty()) { QDir().mkpath(path); watch.addPath(path); } // apagaram a pasta; sem ela não há o que vigiar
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
// Só olha o tipo. Ler o conteúdo travaria o shell se o app que copiou não responde.
bool Files::canPaste() const { const auto m = QGuiApplication::clipboard()->mimeData(); return m && (m->hasFormat(u"x-special/gnome-copied-files"_s) || m->hasFormat(u"text/uri-list"_s)); }
void Files::paste(const QString &dir) {
    QStringList p; bool cut = false; if (!copied(p, cut)) return;
    send(p, dir, cut, !cut); if (cut) { QGuiApplication::clipboard()->clear(); cutting.clear(); emit cutChanged(); }
}
bool Files::sameDisk(const QList<QUrl> &urls, const QString &dir) const {
    struct stat a, b; if (stat(QFile::encodeName(dir), &b)) return false;
    return std::all_of(urls.begin(), urls.end(), [&](const QUrl &u) { return u.isLocalFile() && !lstat(QFile::encodeName(u.toLocalFile()), &a) && a.st_dev == b.st_dev; });
}
void Files::put(const QList<QUrl> &urls, const QString &dir, bool move) { QStringList p; for (const auto &u : urls) if (u.isLocalFile()) p << u.toLocalFile(); send(p, dir, move, !move); }
struct Files::Job : Copy { int id; QString name; int count; bool move; QElapsedTimer age; };
QVariantList Files::jobs() const {
    QVariantList l; for (const auto &j : working) if (j->age.hasExpired(700)) l << QVariantMap{{"id", j->id}, {"name", j->name}, {"count", j->count}, {"move", j->move}, {"done", qint64(j->done)}, {"total", qint64(j->total)}};
    return l;
}
void Files::stop(int id) { for (const auto &j : working) if (j->id == id) j->stop = true; }
void Files::send(const QStringList &from, const QString &dir, bool move, bool other) {
    static QThreadPool pool; static int last = 0; pool.setMaxThreadCount(4); // à parte: uma cópia longa não segura a busca nem o print
    auto job = std::make_shared<Job>(); job->id = ++last; job->name = from.isEmpty() ? QString() : QFileInfo(from.first()).fileName(); job->count = from.size(); job->move = move; job->age.start(); working << job;
    if (!ticking.isActive()) { ticking.callOnTimeout(this, &Files::jobsChanged, Qt::UniqueConnection); ticking.start(250); }
    pool.start([=, this] {
        QStringList names, why, rest; const auto to = QFileInfo(dir).canonicalFilePath();
        for (auto p : from) {
            while (p.size() > 1 && p.endsWith('/')) p.chop(1);
            const QFileInfo i(p); const auto n = i.fileName(); const bool folder = i.isDir() && !i.isSymLink();
            if (!there(p)) { why << say("\"%1\" não existe mais.").arg(n); continue; }
            if (folder && (to + '/').startsWith(i.canonicalFilePath() + '/')) { why << say("Uma pasta não cabe dentro dela mesma."); continue; }
            if (move && QFileInfo(i.path()).canonicalFilePath() == to) { names << n; continue; }
            if (!other && there(to + '/' + n)) { why << say("Já existe \"%1\" nesta pasta. Nada foi trocado.").arg(n); continue; }
            const auto name = freeName(to, n);
            if (move && !renameat2(AT_FDCWD, QFile::encodeName(p), AT_FDCWD, QFile::encodeName(to + '/' + name), RENAME_NOREPLACE)) { names << name; continue; }
            rest << p;
        }
        // Daqui em diante é copiar de verdade. A cópia nasce com um nome escondido e só ganha o nome certo inteira: se faltar luz, não fica um arquivo pela metade parecendo bom.
        for (const auto &p : rest) job->total += Copy::weigh(QFile::encodeName(p).toStdString());
        const int disk = open(QFile::encodeName(to), O_RDONLY | O_DIRECTORY | O_CLOEXEC);
        for (const auto &p : rest) {
            const auto n = QFileInfo(p).fileName(), half = to + u"/.duck-"_s + QUuid::createUuid().toString(QUuid::Id128); auto name = n;
            struct stat a, b; job->far = !lstat(QFile::encodeName(p), &a) && !stat(QFile::encodeName(to), &b) && a.st_dev != b.st_dev;
            int bad = job->tree(QFile::encodeName(p).toStdString(), QFile::encodeName(half).toStdString());
            for (int tries = 0; !bad; tries++) {
                if (other) name = freeName(to, n);
                const auto dest = QFile::encodeName(to + '/' + name);
                if (!renameat2(AT_FDCWD, QFile::encodeName(half), AT_FDCWD, dest, RENAME_NOREPLACE)) break;
                if (errno == EINVAL && !there(to + '/' + name) && !::rename(QFile::encodeName(half), dest)) break; // disco de rede que não conhece o NOREPLACE
                if (errno != EEXIST || !other || tries > 20) bad = errno;
            }
            std::error_code x;
            if (bad) {
                fs::remove_all(fs::path(half.toStdU16String()), x); // só a cópia incompleta que acabamos de criar
                if (bad == ECANCELED) break;
                why << (bad == ENOSPC || bad == EDQUOT ? say("Não há espaço para \"%1\".") : bad == EEXIST ? say("Já existe \"%1\" nesta pasta. Nada foi trocado.") : move ? say("Não deu para mover \"%1\".") : say("Não deu para copiar \"%1\".")).arg(n); continue;
            }
            names << name; if (!move) continue;
            // Outro disco: só apaga a origem depois de tudo estar gravado lá.
            if (disk < 0 || syncfs(disk) || (fs::remove_all(fs::path(p.toStdU16String()), x), x)) why << say("\"%1\" foi copiado, mas não deu para apagar o original.").arg(n);
        }
        if (disk >= 0) close(disk);
        QMetaObject::invokeMethod(this, [=, this] { working.removeOne(job); if (working.isEmpty()) ticking.stop(); emit jobsChanged(); if (!names.isEmpty()) emit done(names, dir); if (!why.isEmpty()) emit failed(why.first()); });
    });
}

// ---- atalhos
static QString trustedList() { return where(QStandardPaths::GenericConfigLocation) + u"/duck-shell/trusted"_s; }
QVariantMap Files::shortcut(const QString &path) const {
    QFile f(path); if (!f.open(QFile::ReadOnly) || f.size() > 1 << 20) return {}; // nenhum atalho de verdade passa de 1 MB
    const auto all = f.readAll(); const auto id = QCryptographicHash::hash(all, QCryptographicHash::Sha256).toHex();
    // Mostra todos os comandos do arquivo, mesmo os repetidos ou de outra parte: nada fica escondido.
    static const QRegularExpression exec(u"^[ \\t]*Exec[ \\t]*=(.*)$"_s, QRegularExpression::MultilineOption), title(u"^[ \\t]*Name[ \\t]*=(.*)$"_s, QRegularExpression::MultilineOption);
    const auto text = QString::fromUtf8(all); QStringList run;
    for (auto i = exec.globalMatch(text); i.hasNext();) if (const auto c = i.next().captured(1).simplified(); !c.isEmpty() && !run.contains(c)) run << c;
    const auto real = QFileInfo(path).canonicalFilePath(); struct stat s; const bool system = !stat(QFile::encodeName(real), &s) && !s.st_uid && !(s.st_mode & 022);
    QFile list(trustedList()); const bool known = list.open(QFile::ReadOnly) && list.readAll().split('\n').contains(id);
    return {{"path", path}, {"name", title.match(text).captured(1).simplified()}, {"command", run.join('\n')}, {"id", QString::fromLatin1(id)}, {"trusted", system || known || real.startsWith(where(QStandardPaths::GenericDataLocation) + u"/applications/"_s)}};
}
void Files::trust(const QString &id) { QFile f(trustedList()); if (f.open(QFile::Append)) f.write(id.toLatin1() + '\n'); }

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
    for (int i = 0; i < max; i++) { auto e = hits[i].e; auto d = all->dirs[e->dir]; const auto p = d + '/' + e->name; const auto m = db.mimeTypeForFile(e->name, QMimeDatabase::MatchExtension); l << QVariantMap{{"name", e->name}, {"path", p}, {"dir", d == home ? say("Pasta pessoal") : d.mid(home.size() + 1)}, {"rank", hits[i].rank}, {"icon", e->folder ? u"folder"_s : m.iconName()}, {"plain", e->folder ? u"folder"_s : m.genericIconName()}}; }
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
    m << QString() << say("Escolher papel de parede") << QVariantMap{{"handle_token", token}, {"accept_label", say("Usar")}}; bus.asyncCall(m);
}
void Files::answered(uint code, const QVariantMap &r) {
    const auto u = r.value(u"uris"_s).toStringList(); if (code || u.isEmpty()) return;
    const auto p = QUrl(u.first()).toLocalFile(); static const QMimeDatabase db;
    if (!db.mimeTypeForFile(p).name().startsWith(u"image/")) emit failed(say("Este arquivo não é uma imagem."));
    else if (!QImageReader(p).canRead()) emit failed(say("Falta no sistema o suporte a imagens .%1.").arg(QFileInfo(p).suffix().toLower()));
    else emit picked(p);
}
