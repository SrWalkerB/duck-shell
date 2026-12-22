#include "heart.h"
#include <cstddef>
#include <cstring>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

Heart::Heart(QObject *parent) : QObject(parent), to(qgetenv("NOTIFY_SOCKET")) {
    if (to.isEmpty() || to.size() >= int(sizeof(sockaddr_un::sun_path))) return; // aberto à mão, fora do systemd
    connect(&timer, &QTimer::timeout, this, &Heart::beat); timer.start(4000); beat();
}
void Heart::beat() {
    sockaddr_un a{}; a.sun_family = AF_UNIX; memcpy(a.sun_path, to.constData(), to.size());
    if (a.sun_path[0] == '@') a.sun_path[0] = 0;
    int fd = socket(AF_UNIX, SOCK_DGRAM | SOCK_CLOEXEC, 0); if (fd < 0) return;
    static const char say[] = "WATCHDOG=1";
    sendto(fd, say, sizeof say - 1, MSG_NOSIGNAL | MSG_DONTWAIT, reinterpret_cast<sockaddr *>(&a), socklen_t(offsetof(sockaddr_un, sun_path) + to.size()));
    close(fd);
}
