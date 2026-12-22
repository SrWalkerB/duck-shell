pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Duck

// Pendrives e discos externos: ficam prontos ao conectar, aparecem na área de trabalho e saem com "Ejetar".
Singleton {
    id: root
    readonly property var list: Drives.list
    readonly property var shown: list.filter(d => !out[d.id]) // ejetado e ainda no lugar (CD, cartão) não aparece mais
    property var known: ({})    // id → como estava da última vez
    property var out: ({})      // ejetados que continuam conectados
    property var wanted: ({})   // abrir assim que ficar pronto
    property var told: ({})     // avisar quando ficar pronto
    property var asking: null   // qual está pedindo senha
    property bool wrong: false
    property bool started: false
    function find(id) { return list.find(d => d.id === id); }
    function has(map, id, on) { const m = Object.assign({}, map); if (on) m[id] = true; else delete m[id]; return m; }

    function look() {
        if (!Drives.ready || Drives.away) return; // com a tela bloqueada, nada que se conecte é aberto
        const now = {}, was = known, quiet = !started; list.forEach(d => now[d.id] = d); known = now; started = true;
        for (const id in was) if (!now[id]) left(was[id]);
        for (const id in now) if (!was[id]) came(now[id], quiet);
    }
    function came(d, quiet) {
        out = has(out, d.id, false);
        if (asking && asking.id === d.from) return; // ainda destrancando: montar agora faria o sistema pedir a senha de administrador
        if (wanted[d.from]) { wanted = has(has(wanted, d.from, false), d.id, true); quiet = true; }
        if (d.locked) { if (!quiet) note(d, qsTr("%1 foi conectado").arg(d.name), qsTr("Está protegido com senha."), { open: qsTr("Abrir") }); return; }
        if (!quiet) told = has(told, d.id, true);
        d.path ? mounted(d.id, d.path) : Drives.mount(d.id);
    }
    function left(d) {
        const gone = out[d.id] || d.busy, inside = list.some(x => x.from === d.id); out = has(out, d.id, false); told = has(told, d.id, false);
        if (asking?.id === d.id && !list.some(x => x.from === d.id)) asking = null;
        if (!inside) wanted = has(wanted, d.id, false);
        if (!gone) hush(d); // ejetado: o aviso que está lá é o "Pode tirar"
        if (gone || inside) return; // foi ejetado, ou só abriu com a senha
        if (d.path && d.writable) note(d, qsTr("%1 saiu sem ejetar").arg(d.name), qsTr("Se você copiou algo para ele agora, confira se foi gravado. Da próxima vez, use Ejetar antes de tirar."), {});
    }
    function mounted(id, path) {
        const d = find(id); if (!d) return; out = has(out, id, false);
        if (told[id]) { const s = Drives.space(path); note(d, qsTr("%1 está pronto").arg(d.name), s[1] ? qsTr("%1 livres de %2").arg(size(s[0])).arg(size(s[1])) : "", { open: qsTr("Abrir"), eject: qsTr("Ejetar") }); }
        if (wanted[id] || (told[id] && Store.data.diskOpen)) Desktop.open(path);
        told = has(told, id, false); wanted = has(wanted, id, false);
    }
    function open(id) {
        const d = find(id); if (!d) return;
        if (d.locked) { wrong = false; asking = d; } else if (d.path) Desktop.open(d.path); else { wanted = has(wanted, id, true); Drives.mount(id); }
    }
    function unlock(password) { wrong = false; wanted = has(wanted, asking.id, true); Drives.unlock(asking.id, password); }
    function eject(id) { const d = find(id); if (!d || d.busy) return; hush(d); leaving = d; Drives.eject(id); slow.restart(); }
    property var leaving: null
    Timer { id: slow; interval: 700; onTriggered: if (root.leaving) Ui.say("eject", qsTr("Terminando de gravar. Não tire ainda")) }
    function size(b) { const g = b / 1e9; return g < 1 ? Math.round(b / 1e6) + " MB" : String(g < 10 ? Math.round(g * 10) / 10 : g < 1000 ? Math.round(g) : Math.round(g / 100) / 10).replace(".", Lang.now === "en" ? "." : ",") + (g < 1000 ? " GB" : " TB"); }
    function info(d) { if (d.busy) return qsTr("Terminando de gravar. Não tire ainda"); if (d.locked) return qsTr("Protegido com senha"); if (!d.path) return out[d.id] ? qsTr("Já pode tirar") : qsTr("Não está aberto"); const s = Drives.space(d.path); return s[1] ? qsTr("%1 livres de %2").arg(size(s[0])).arg(size(s[1])) : ""; }

    // ---- avisos
    property var notes: ({}) // id → título do último aviso dele
    function hush(d) { const t = notes[d.id]; if (t) Notices.list.filter(n => n.appName === qsTr("Discos") && n.summary === t).forEach(n => n.dismiss()); }
    function note(d, title, text, acts) {
        hush(d); notes[d.id] = title;
        const a = []; for (const k in acts) a.push("-A", k + "=" + acts[k]);
        noteC.createObject(root, { disk: d.id, command: ["notify-send", "-a", qsTr("Discos"), "-i", Quickshell.iconPath(d.icon, true) ? d.icon : d.plain, ...a, "--", title, text] });
    }
    Component { id: noteC; Process { id: p; property string disk; running: true; stdout: StdioCollector { onStreamFinished: { const t = text.trim(); if (t === "open") root.open(p.disk); else if (t === "eject") root.eject(p.disk); } } onExited: p.destroy(1000) } }

    Component.onCompleted: look()
    Connections {
        target: Drives
        function onAwayChanged() { root.look(); }
        function onChanged() { Qt.callLater(root.look); }
        function onMounted(id, path) { root.mounted(id, path); }
        function onUnlocked(id) { root.asking = null; const d = root.list.find(x => x.from === id); if (d) root.came(d, true); }
        function onEjected(id) { const d = root.known[id] ?? root.leaving; root.leaving = null; slow.stop(); if (!d) return; root.out = root.has(root.out, id, root.find(id) !== undefined); root.note(d, qsTr("Pode tirar %1").arg(d.name), qsTr("Tudo foi gravado."), {}); }
        function onFailed(id, what, users) {
            const d = root.known[id] ?? root.leaving; if (what === "unlock") { root.wrong = true; root.wanted = root.has(root.wanted, id, false); return; }
            root.wanted = root.has(root.wanted, id, false); root.told = root.has(root.told, id, false); root.leaving = null; slow.stop(); if (!d) return;
            const who = [...new Set(users.map(u => u === "quickshell" ? qsTr("uma cópia que ainda não terminou") : Apps.find(u)?.name ?? u))].join(", ");
            if (what === "mount") root.note(d, qsTr("Não deu para abrir %1").arg(d.name), qsTr("Ele pode estar sem formatar, com defeito ou em um formato que este sistema não lê."), {});
            else if (what === "busy") root.note(d, qsTr("%1 ainda está em uso").arg(d.name), who ? qsTr("Feche antes: %1.").arg(who) : qsTr("Feche os arquivos dele e tente de novo."), { eject: qsTr("Tentar de novo") });
            else root.note(d, qsTr("Não deu para ejetar %1").arg(d.name), qsTr("Espere um pouco e tente de novo."), { eject: qsTr("Tentar de novo") });
        }
    }
}
