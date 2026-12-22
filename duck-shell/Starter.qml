pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Apps básicos que podem faltar num sistema limpo. O shell não traz nenhum: só mostra o que falta e instala o que a pessoa marcar.
Singleton {
    id: root
    // Os pacotes têm o mesmo nome no Fedora e no Arch; "arch" é o que só lá vem separado.
    readonly property var kinds: [
        { id: "web", name: "Navegador", app: "Firefox", icon: "firefox", packages: ["firefox"], any: ["WebBrowser"] },
        { id: "files", name: "Gerenciador de arquivos", app: "Arquivos, do GNOME", icon: "org.gnome.Nautilus", packages: ["nautilus"], any: ["FileManager"] },
        { id: "terminal", name: "Terminal", app: "Ptyxis", icon: "org.gnome.Ptyxis", packages: ["ptyxis"], any: ["TerminalEmulator"] },
        { id: "text", name: "Bloco de notas", app: "Editor de Texto, do GNOME", icon: "org.gnome.TextEditor", packages: ["gnome-text-editor"], any: ["TextEditor"] },
        { id: "photos", name: "Fotos", app: "Visualizador de Imagens, do GNOME", icon: "org.gnome.Loupe", packages: ["loupe"], any: ["Viewer", "Photography"], all: "Graphics" },
        { id: "video", name: "Vídeos", app: "Reprodutor de Vídeo, do GNOME", icon: "org.gnome.Showtime", packages: ["showtime"], arch: ["gst-libav"], any: ["Player"], all: "AudioVideo" }]
    function find(id) { return kinds.find(k => k.id === id); }
    function has(k) { return Apps.visible.some(e => { const c = e.categories ?? []; return !e.runInTerminal && c.some(x => k.any.includes(x)) && (!k.all || c.includes(k.all)); }); }
    readonly property var missing: Apps.count > 0 ? kinds.filter(k => !has(k)) : []

    property string manager // dnf ou pacman; vazio se não der para instalar por aqui
    Process { running: true; command: ["sh", "-c", "[ -e /run/ostree-booted ] || for m in dnf pacman; do command -v $m >/dev/null && echo $m && break; done"]; stdout: StdioCollector { onStreamFinished: root.manager = text.trim() } }

    property var busy: []       // o que está sendo instalado agora
    property var waiting: []    // pedido feito enquanto outro ainda instala
    property string step        // "12 de 80"
    property string error
    property bool cancelled: false
    signal finished(var ids, string error)
    readonly property string log: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/duck-install.log"
    function install(ids) {
        ids = ids.filter(i => !busy.includes(i) && !waiting.includes(i)); if (!ids.length) return;
        if (busy.length) { waiting = [...waiting, ...ids]; return; }
        error = ""; step = ""; busy = ids;
        const l = [].concat(...ids.map(i => [...find(i).packages, ...(manager === "pacman" ? find(i).arch ?? [] : [])]));
        // Fora do shell: se ele reiniciar no meio, a instalação termina do mesmo jeito. O pkexec é quem pede a senha.
        job.command = ["systemd-run", "--user", "--scope", "--quiet", "--collect", "sh", "-c", '[ "$(nmcli networking connectivity 2>/dev/null)" = none ] && exit 8; log=$1 m=$2; shift 2; case $m in dnf) set -- install -y "$@" ;; pacman) set -- -S --noconfirm --needed "$@" ;; *) exit 9 ;; esac; exec pkexec "$m" "$@" >"$log" 2>&1 </dev/null', "sh", log, manager, ...l];
        job.running = true;
    }
    function why(code, t) {
        if (code === 126 || code === 127) return "Você cancelou o pedido de senha. Nada foi instalado.";
        if (code === 9) return "Não sei instalar apps neste sistema. Use a loja dele.";
        if (/unable to lock database|waiting for .*lock/i.test(t)) return "Outro programa está instalando algo agora. Espere ele terminar e tente de novo.";
        if (code === 8 || /could not resolve|resolving timed out|failed to connect|connection timed out|network is unreachable|curl error \((6|7|28)\)/i.test(t)) return "Sem internet. Conecte e tente de novo.";
        if (/error: 404|target not found|database file for .* does not exist/i.test(t)) return "O sistema precisa ser atualizado antes. No Arch: sudo pacman -Syu";
        if (/no space left|not enough free disk space|needs .* more space|more space needed/i.test(t)) return "Não há espaço livre no disco.";
        return "Não deu certo. O registro está em " + log;
    }
    Process { id: job; onExited: code => { out.reload(); out.waitForJob(); root.end(code); } }
    function end(code) {
        const ids = busy, e = code ? why(code, out.text()) : "";
        busy = []; step = ""; error = e; cancelled = code === 126 || code === 127; finished(ids, e);
        if (!e && waiting.length) { const w = waiting; waiting = []; install(w); } else waiting = [];
    }
    FileView { id: out; path: root.log; blockLoading: true; printErrors: false }
    Timer { interval: 800; repeat: true; running: root.busy.length > 0; onTriggered: { out.reload(); const m = [...out.text().matchAll(/[(\[]\s*(\d+)\/(\d+)[)\]]/g)].pop(); root.step = m ? `${m[1]} de ${m[2]}` : ""; } }
    // Quem já fechou a janela fica sabendo por um aviso.
    onFinished: (ids, e) => { if (Ui.welcome || cancelled) return; Quickshell.execDetached(["notify-send", "-a", "Duck Shell", "-i", e ? "dialog-warning" : "system-software-install", e ? "Os apps não foram instalados" : ids.length > 1 ? "Apps instalados" : "App instalado", e || ids.map(i => find(i).app.split(",")[0]).join(", ")]); }
}
