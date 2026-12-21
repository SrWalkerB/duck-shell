// Pede ao KWin a imagem de telas e janelas para compartilhar: duck-cast CURSOR screen:NOME window:ID ...
// Fica fora do shell porque o KWin esconde do vídeo as janelas de quem pede, e a barra, a dock e o fundo sumiriam.
// Escreve os números dos vídeos numa linha e vive até o shell fechar a entrada ou o KWin encerrar.
#include "zkde-screencast-unstable-v1.h"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <poll.h>
#include <string>
#include <unistd.h>
#include <vector>
#include <wayland-client.h>
struct Screen { wl_output *o; std::string name; };
static std::vector<Screen *> screens; static zkde_screencast_unstable_v1 *cast; static std::vector<uint32_t> nodes;

static const wl_output_listener outputEvents{
    .geometry = [](void *, wl_output *, int32_t, int32_t, int32_t, int32_t, int32_t, const char *, const char *, int32_t) {}, .mode = [](void *, wl_output *, uint32_t, int32_t, int32_t, int32_t) {},
    .done = [](void *, wl_output *) {}, .scale = [](void *, wl_output *, int32_t) {},
    .name = [](void *d, wl_output *, const char *n) { static_cast<Screen *>(d)->name = n; }, .description = [](void *, wl_output *, const char *) {}};
static const wl_registry_listener globals{
    .global = [](void *, wl_registry *r, uint32_t id, const char *i, uint32_t v) {
        if (!strcmp(i, zkde_screencast_unstable_v1_interface.name)) cast = static_cast<zkde_screencast_unstable_v1 *>(wl_registry_bind(r, id, &zkde_screencast_unstable_v1_interface, std::min(v, 5u)));
        if (!strcmp(i, wl_output_interface.name) && v >= 4) { auto s = new Screen{static_cast<wl_output *>(wl_registry_bind(r, id, &wl_output_interface, 4)), {}}; wl_output_add_listener(s->o, &outputEvents, s); screens.push_back(s); }
    }, .global_remove = [](void *, wl_registry *, uint32_t) {}};
using S = zkde_screencast_stream_unstable_v1;
static const zkde_screencast_stream_unstable_v1_listener events{
    .closed = [](void *, S *) { exit(0); },
    .created = [](void *d, S *, uint32_t n) {
        nodes[reinterpret_cast<size_t>(d)] = n;
        if (std::find(nodes.begin(), nodes.end(), 0u) == nodes.end()) { for (auto x : nodes) printf("%u ", x); puts(""); fflush(stdout); }
    },
    .failed = [](void *, S *, const char *why) { fprintf(stderr, "%s\n", why); exit(1); },
    .serial = [](void *, S *, uint32_t, uint32_t) {}};

int main(int argc, char **argv) {
    auto d = wl_display_connect(nullptr); if (!d || argc < 3) return 2;
    wl_registry_add_listener(wl_display_get_registry(d), &globals, nullptr); wl_display_roundtrip(d); wl_display_roundtrip(d);
    if (!cast) { fputs("o KWin não autorizou o duck-cast\n", stderr); return 3; }
    const uint32_t pointer = atoi(argv[1]); nodes.resize(argc - 2);
    for (int i = 2; i < argc; i++) {
        const std::string a = argv[i]; S *s = nullptr;
        if (a.starts_with("window:")) s = zkde_screencast_unstable_v1_stream_window(cast, a.c_str() + 7, pointer);
        else for (auto o : screens) if (a == "screen:" + o->name) s = zkde_screencast_unstable_v1_stream_output(cast, o->o, pointer);
        if (!s) return 4;
        zkde_screencast_stream_unstable_v1_add_listener(s, &events, reinterpret_cast<void *>(size_t(i - 2)));
    }
    pollfd p[2]{{wl_display_get_fd(d), POLLIN, 0}, {STDIN_FILENO, 0, 0}}; // o shell fechou: POLLHUP
    while (true) {
        while (wl_display_prepare_read(d)) wl_display_dispatch_pending(d);
        wl_display_flush(d);
        if (poll(p, 2, -1) < 0 || p[1].revents) { wl_display_cancel_read(d); return 0; }
        if (p[0].revents & POLLIN) wl_display_read_events(d); else wl_display_cancel_read(d);
        if (p[0].revents & (POLLHUP | POLLERR) || wl_display_dispatch_pending(d) < 0) return 0;
    }
}
