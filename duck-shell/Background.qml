pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Apps que continuam rodando sem janela. O systemd separa cada app aberto e diz quanta memória ele usa.
Singleton {
    id: bg
    property var units: []
    property var stopped: []
    readonly property var list: { const seen = {}; return units.filter(u => { if (stopped.includes(u.unit)) return false; const e = Apps.find(u.app); if (!e || e.noDisplay || seen[e.id] || Windows.list.some(w => w.appId === e.id)) return false; seen[e.id] = true; return true; }); }
    function refresh() { read.running = true; }
    function stop(u) { stopped = [...stopped, u.unit]; Quickshell.execDetached(["systemctl", "--user", "stop", u.unit]); }
    Process {
        id: read
        running: true
        command: ["systemctl", "--user", "show", "app-*.scope", "app-*.service", "dbus-*.service", "-p", "Id,MemoryCurrent"]
        stdout: StdioCollector {
            onStreamFinished: bg.units = text.split("\n\n").map(b => {
                const id = b.match(/Id=(.*)/)?.[1] ?? "", mem = +(b.match(/MemoryCurrent=(\d+)/)?.[1] ?? 0);
                const app = id.replace(/\\x([0-9a-f]{2})/g, (_, h) => String.fromCharCode(parseInt(h, 16))).match(/^(?:app-duck-(.+)-\d+\.scope|dbus-:[\d.]+-(.+)@\d+\.service|app-flatpak-(.+)-\d+\.scope)$/);
                return { unit: id, mem: Math.round(mem / 1048576), app: app?.[1] ?? app?.[2] ?? app?.[3] ?? "" };
            }).filter(u => u.app)
        }
    }
    // Só confere quando uma janela abre ou fecha, com folga para o app terminar de sair.
    Connections { target: Windows; function onListChanged() { later.restart(); } }
    Timer { interval: 30000; repeat: true; running: bg.list.length > 0; onTriggered: bg.refresh() } // o app pode sair sozinho, sem janela nenhuma mudar
    Timer { id: later; interval: 2500; onTriggered: bg.refresh() }
}
