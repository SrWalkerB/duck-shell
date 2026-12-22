import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Problemas: o que caiu nos últimos 30 dias e o registro do shell, para ler ou mandar a quem for ajudar.
ColumnLayout {
    id: page
    property var falls: [] // uma linha por programa: { exe, times, last, pid, gone }
    property bool ready: false
    property string busy
    function name(exe) { const b = exe.split("/").pop(); return b === "quickshell" ? "Duck Shell" : b.startsWith("kwin") ? "Janelas (KWin)" : Apps.find(b)?.name ?? b; }
    function when(us) { const d = new Date(us / 1000), days = Math.round((new Date().setHours(0, 0, 0, 0) - new Date(d).setHours(0, 0, 0, 0)) / 864e5); return (days < 1 ? "hoje" : days < 2 ? "ontem" : Qt.locale("pt_BR").toString(d, "d 'de' MMMM")) + " às " + Qt.formatTime(d, "HH:mm"); }
    function report(how, f) { if (make.running) return; make.how = how; make.command = ["sh", Quickshell.shellPath("problems.sh"), "report", ...(f ? [String(f.last), String(f.pid)] : [])]; make.running = true; }
    spacing: 24
    Process {
        running: true; command: ["sh", Quickshell.shellPath("problems.sh"), "list", "gone"]
        stdout: StdioCollector { onStreamFinished: {
            const by = {}, [json, ...gone] = text.trim().split("\n"); let l = []; try { l = JSON.parse(json); } catch (e) {}
            l.forEach(c => { const f = by[c.exe] ?? { exe: c.exe, times: 0, last: 0, pid: 0, gone: gone.includes(c.exe) }; by[c.exe] = f; f.times++; if (c.time > f.last) { f.last = c.time; f.pid = c.pid; } });
            page.falls = Object.values(by).sort((a, b) => b.last - a.last); page.ready = true;
        } }
    }
    Process {
        id: make
        property string how
        stdout: StdioCollector { onStreamFinished: { if (make.how === "copy") { Quickshell.clipboardText = text; Ui.say("copy", "Detalhes copiados"); } else { paper.setText(text); Desktop.open(paper.path); } } }
    }
    FileView { id: paper; path: Quickshell.env("XDG_RUNTIME_DIR") + "/duck-shell-detalhes.txt"; preload: false; blockWrites: true; printErrors: false }

    component Entry: ColumnLayout {
        id: en
        property string title
        property string note
        property var fall: null
        Layout.fillWidth: true; spacing: 0
        RowLayout {
            Layout.fillWidth: true; Layout.minimumHeight: 58; spacing: 10
            ColumnLayout { spacing: 1; Label { Layout.fillWidth: true; text: en.title; font.weight: Font.Medium } Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: en.note } }
            TextButton { text: "Ver"; onClicked: page.report("open", en.fall) }
            TextButton { text: "Copiar"; onClicked: page.report("copy", en.fall) }
        }
        Rule {}
    }
    ColumnLayout {
        Layout.fillWidth: true; spacing: 0
        Label { text: "Fecharam sozinhos nos últimos 30 dias"; bold: true }
        Label { visible: page.ready && !page.falls.length; Layout.fillWidth: true; Layout.topMargin: 14; dim: true; text: "Nenhum programa caiu." }
        Repeater { model: page.falls.slice(0, 12); Entry { required property var modelData; fall: modelData; title: page.name(modelData.exe); note: (modelData.times > 1 ? modelData.times + " vezes, a última " : "Uma vez, ") + page.when(modelData.last) + (modelData.gone ? ". Não está mais instalado" : "") } }
    }
    ColumnLayout {
        Layout.fillWidth: true; spacing: 0
        Label { text: "Registro"; bold: true }
        Entry { title: "O que o Duck Shell anotou"; note: "Desde que o computador foi ligado" }
    }
    Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: "Tudo isto fica só neste computador. Os detalhes podem ter nomes de arquivos seus: leia antes de mandar para alguém." }
}
