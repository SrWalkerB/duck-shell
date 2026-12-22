pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Rede pelo NetworkManager. O "nmcli monitor" avisa quando algo muda, então não há consulta repetida.
Singleton {
    id: net
    property bool available: false
    property bool radio: false
    property var devices: []
    property var list: []
    property var known: []
    property string busy
    property string error
    property string refused
    readonly property var cable: devices.find(d => d.type === "ethernet" && d.on) ?? null
    readonly property var wifi: devices.find(d => d.type === "wifi") ?? null
    readonly property bool online: cable !== null || wifi?.on === true
    readonly property string icon: cable ? "cable" : wifi?.on ? "wifi" : "offline"
    readonly property string label: busy ? qsTr("Conectando…") : cable ? qsTr("Cabo") : wifi?.on ? wifi.name : wifi && !radio ? qsTr("Desligada") : qsTr("Sem conexão")

    // O nmcli separa por ":" e protege os que fazem parte do nome.
    function split(line) { return line.replace(/\\(.)/g, (_, c) => c === ":" ? "\u0001" : c).split(":").map(p => p.replace(/\u0001/g, ":")); }
    function setRadio(on) { Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"]); }
    function scan() { scanner.running = true; }
    function connect(ssid, password) {
        if (join.running) return;
        busy = ssid; error = ""; join.secret = password ?? "";
join.command = password ? ["sh", Quickshell.shellPath("wifi.sh"), ssid, list.find(n => n.ssid === ssid)?.security ?? ""] : ["env", "LC_ALL=C", "nmcli", "--wait", "25", "device", "wifi", "connect", ssid];
        join.running = true;
    }
    function disconnect() { if (wifi) Quickshell.execDetached(["nmcli", "device", "disconnect", wifi.device]); }

    Process { id: monitor; command: ["nmcli", "monitor"]; running: true; stdout: SplitParser { onRead: soon.restart() } }
    Timer { id: soon; interval: 250; onTriggered: { state.running = true; if (Ui.open === "quick" || Ui.settings || Ui.welcome) net.scan(); } }
    Process {
        id: state
        running: true
        command: ["sh", "-c", "export LC_ALL=C; nmcli -t -f TYPE,STATE,DEVICE,CONNECTION device && echo '#' && nmcli -t radio wifi && nmcli -t -f NAME,TYPE connection show"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [a, b] = text.split("\n#\n");
                net.available = b !== undefined; if (!net.available) return;
                net.devices = a.split("\n").filter(Boolean).map(net.split).filter(d => d[1] !== "unmanaged").map(([type, st, device, name]) => ({ type, on: st.startsWith("connected"), device, name }));
                const rest = b.split("\n"); net.radio = rest[0] === "enabled";
                net.known = rest.slice(1).map(net.split).filter(c => c[1] === "802-11-wireless").map(c => c[0]);
            }
        }
    }
    Process {
        id: scanner
        command: ["env", "LC_ALL=C", "nmcli", "-t", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const best = {};
                for (const [use, signal, security, ssid] of text.split("\n").filter(Boolean).map(net.split)) if (ssid && (use === "*" || !best[ssid] || (!best[ssid].on && +signal > best[ssid].signal))) best[ssid] = { ssid, signal: +signal, security, locked: security !== "", on: use === "*" };
                net.list = Object.values(best).sort((x, y) => y.on - x.on || y.signal - x.signal);
            }
        }
    }
    Process {
        id: join
        property string secret
        stdinEnabled: true
        onStarted: if (secret) { write(secret + "\n"); secret = ""; }
        onExited: code => {
            net.refused = code ? net.busy : ""; net.error = code ? qsTr("Não deu para conectar em %1. Confira a senha.").arg(net.busy) : ""; net.busy = ""; soon.restart();
        }
    }
}
