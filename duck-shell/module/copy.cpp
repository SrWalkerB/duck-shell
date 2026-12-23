#include "copy.h"
#include <cerrno>
#include <climits>
#include <cstring>
#include <dirent.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

struct Fd { int n; ~Fd() { if (n >= 0) close(n); } };

// Chama f para cada item da pasta; para no primeiro erro.
static int each(const std::string &dir, auto f) {
    auto h = opendir(dir.c_str()); if (!h) return errno;
    int bad = 0;
    for (;;) {
        errno = 0; auto e = readdir(h); if (!e) { bad = errno; break; }
        if (!strcmp(e->d_name, ".") || !strcmp(e->d_name, "..")) continue;
        if ((bad = f(dir + '/' + e->d_name))) break;
    }
    closedir(h); return bad;
}

qint64 Copy::weigh(const std::string &path) {
    struct stat s; if (lstat(path.c_str(), &s)) return 0;
    if (S_ISREG(s.st_mode)) return s.st_size;
    qint64 n = 0; if (S_ISDIR(s.st_mode)) each(path, [&](const std::string &p) { n += weigh(p); return 0; });
    return n;
}

int Copy::file(const std::string &from, const std::string &to, const struct stat &s) {
    const Fd in{open(from.c_str(), O_RDONLY | O_CLOEXEC | O_NOFOLLOW)}; if (in.n < 0) return errno;
    const Fd out{open(to.c_str(), O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0600)}; if (out.n < 0) return errno;
    std::vector<char> buf; bool direct = true; off_t at = 0, sent = 0, before = 0; const off_t window = 16 << 20;
    for (;;) {
        if (stop) return ECANCELED;
        ssize_t n = 0;
        if (direct) { // o sistema copia sozinho; no mesmo disco, nem gasta espaço
            n = copy_file_range(in.n, nullptr, out.n, nullptr, window, 0);
            if (n < 0 && errno == EINTR) continue;
            if (n < 0 && (errno == ENOSPC || errno == EDQUOT || errno == EIO)) return errno;
            if (n <= 0) { direct = false; buf.resize(1 << 20); continue; } // não sabe copiar entre estes dois, ou acabou: confere lendo
        } else {
            n = read(in.n, buf.data(), buf.size());
            if (n < 0) { if (errno == EINTR) continue; return errno; }
            if (!n) break;
            for (ssize_t w = 0; w < n;) { const auto k = write(out.n, buf.data() + w, n - w); if (k >= 0) w += k; else if (errno != EINTR) return errno; }
        }
        at += n; done += n;
        if (far && at - sent >= window) { // manda gravar este pedaço e espera o anterior
            sync_file_range(out.n, sent, at - sent, SYNC_FILE_RANGE_WRITE);
            if (sent > before) sync_file_range(out.n, before, sent - before, SYNC_FILE_RANGE_WAIT_BEFORE | SYNC_FILE_RANGE_WRITE | SYNC_FILE_RANGE_WAIT_AFTER);
            before = sent; sent = at;
        }
    }
    // Pendrive em FAT não guarda permissões; não é motivo para recusar a cópia.
    (void)!fchmod(out.n, s.st_mode & 0777); const timespec t[2]{s.st_atim, s.st_mtim}; futimens(out.n, t);
    return 0;
}

int Copy::tree(const std::string &from, const std::string &to) {
    struct stat s; if (stop) return ECANCELED;
    if (lstat(from.c_str(), &s)) return errno;
    const timespec t[2]{s.st_atim, s.st_mtim};
    if (S_ISREG(s.st_mode)) return file(from, to, s);
    if (S_ISLNK(s.st_mode)) {
        char l[PATH_MAX]; const auto n = readlink(from.c_str(), l, sizeof l - 1); if (n < 0) return errno;
        l[n] = 0; if (symlink(l, to.c_str())) return errno;
        utimensat(AT_FDCWD, to.c_str(), t, AT_SYMLINK_NOFOLLOW); return 0;
    }
    if (!S_ISDIR(s.st_mode)) return ENOTSUP;
    if (mkdir(to.c_str(), 0700)) return errno;
    if (const int bad = each(from, [&](const std::string &p) { return tree(p, to + p.substr(from.size())); })) return bad;
    (void)!chmod(to.c_str(), s.st_mode & 0777); utimensat(AT_FDCWD, to.c_str(), t, 0); // por último: pôr arquivos dentro muda a data da pasta
    return 0;
}
