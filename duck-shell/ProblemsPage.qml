import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Duck

// Problemas: o que caiu nos últimos 30 dias e o registro do shell, para ler ou mandar a quem for ajudar.
ColumnLayout {
    id: page
    property var falls: [] // uma linha por programa: { exe, times, last, pid, gone }
    property bool ready: false
    property string busy
    function name(exe) { const b = exe.split("/").pop(); return b === "quickshell" ? "Duck Shell" : b.startsWith("kwin") ? qsTr("Janelas (KWin)") : Apps.find(b)?.name ?? b; }
    function when(us) { const d = new Date(us / 1000), days = Math.round((new Date().setHours(0, 0, 0, 0) - new Date(d).setHours(0, 0, 0, 0)) / 864e5); return qsTr("%1 às %2").arg(days < 1 ? qsTr("hoje") : days < 2 ? qsTr("ontem") : Qt.locale(Lang.locale).toString(d, qsTr("d 'de' MMMM"))).arg(Qt.formatTime(d, "HH:mm")); }
    function report(how, f) { if (make.running) return; make.how = how; make.command = ["env", "DUCK_LANG=" + Lang.now, "sh", Quickshell.shellPath("problems.sh"), "report", ...(f ? [String(f.last), String(f.pid)] : [])]; make.running = true; }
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
        stdout: StdioCollector { onStreamFinished: { if (make.how === "copy") { Quickshell.clipboardText = text; Ui.say("copy", qsTr("Detalhes copiados")); } else { paper.setText(text); Desktop.open(paper.path); } } }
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
            TextButton { text: qsTr("Ver"); onClicked: page.report("open", en.fall) }
            TextButton { text: qsTr("Copiar"); onClicked: page.report("copy", en.fall) }
        }
        Rule {}
    }
    ColumnLayout {
        Layout.fillWidth: true; spacing: 0
        Label { text: qsTr("Fecharam sozinhos nos últimos 30 dias"); bold: true }
        Label { visible: page.ready && !page.falls.length; Layout.fillWidth: true; Layout.topMargin: 14; dim: true; text: qsTr("Nenhum programa caiu.") }
        Repeater { model: page.falls.slice(0, 12); Entry { required property var modelData; fall: modelData; title: page.name(modelData.exe); note: (modelData.times > 1 ? qsTr("%1 vezes, a última %2").arg(modelData.times) : qsTr("Uma vez, %2")).replace("%2", page.when(modelData.last)) + (modelData.gone ? ". " + qsTr("Não está mais instalado") : "") } }
    }
    ColumnLayout {
        Layout.fillWidth: true; spacing: 0
        Label { text: qsTr("Registro"); bold: true }
        Entry { title: qsTr("O que o Duck Shell anotou"); note: qsTr("Desde que o computador foi ligado") }
    }
    Label { Layout.fillWidth: true; dim: true; wrapMode: Text.Wrap; text: qsTr("Tudo isto fica só neste computador. Os detalhes podem ter nomes de arquivos seus: leia antes de mandar para alguém.") }
}
