pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Duck

// Os ícones da área de trabalho: o que há na pasta, em que célula da grade cada um está, o que está escolhido.
Singleton {
    id: d
    readonly property int cell: 108
    property int cols: 1
    property int rows: 1
    property var sel: []            // chaves escolhidas
    property string naming          // chave que está sendo renomeada
    property var moving: []         // chaves sendo arrastadas agora
    property var want: null         // célula onde devem cair os próximos arquivos que chegarem
    property var pos: ({})          // chave → [coluna, linha], guardado em desktop.json
    property var cut: []

    Folder { id: folder; path: Store.data.deskIcons ? Files.desktop : "" }
    Folder { id: bin; light: true; path: Quickshell.env("HOME") + "/.local/share/Trash/files" }
    readonly property bool trashFull: bin.entries.length > 0
    readonly property string trashIcon: trashFull ? "user-trash-full" : "user-trash"
    readonly property var disks: !Store.data.deskDisks ? [] : Disks.shown.map(d => ({ key: ":disk-" + d.id, name: d.busy ? qsTr("Não tire ainda") : d.name, path: d.path, folder: d.path !== "" && d.writable, fixed: true, disk: d.id, icon: d.icon, plain: d.plain }))
    readonly property var places: !Store.data.deskPlaces ? [] : [
        { key: ":documents", name: qsTr("Documentos"), path: Files.place("documents"), folder: true, fixed: true, icon: "folder-documents", plain: "folder" },
        { key: ":downloads", name: qsTr("Downloads"), path: Files.place("downloads"), folder: true, fixed: true, icon: "folder-download", plain: "folder" },
        { key: ":trash", name: qsTr("Lixeira"), path: "trash:///", fixed: true, icon: trashIcon, plain: "user-trash" }]
    readonly property var fixed: [...places, ...disks]
    readonly property var items: !Store.data.deskIcons ? [] : [...fixed, ...folder.entries.map(e => Object.assign({ key: e.name }, e))]
    readonly property var cells: layout(items.map(i => i.key)) // chave → [coluna, linha]
    readonly property int rest: items.length - Object.keys(cells).length
    onItemsChanged: { const on = items.map(i => i.key); sel = sel.filter(k => on.includes(k)); if (naming && !on.includes(naming)) naming = ""; settle.restart(); }
    onColsChanged: settle.restart()
    Timer { id: settle; interval: 300; onTriggered: if (d.cols > 1 && Object.keys(d.cells).some(k => !d.pos[k])) d.place({}) } // quem chega ganha lugar fixo
    function item(k) { return items.find(i => i.key === k); }

    // ---- grade
    function layout(keys) {
        const at = {}, taken = {}, put = (k, p) => { at[k] = p; taken[p] = true; };
        if (keys.length > cols * rows) taken[[cols - 1, rows - 1]] = true; // a última célula vira "Mais N"
        for (const k of keys) { const p = pos[k]; if (p && p[0] < cols && p[1] < rows && !taken[p]) put(k, [p[0], p[1]]); }
        let c = 0, r = 0;
        for (const k of keys) { if (at[k]) continue; while (c < cols && taken[[c, r]]) if (++r === rows) { r = 0; c++; } if (c >= cols) break; put(k, [c, r]); }
        return at;
    }
    function near(taken, w) { let best = null, bd = 1e9; for (let c = 0; c < cols; c++) for (let r = 0; r < rows; r++) { const x = (c - w[0]) ** 2 + (r - w[1]) ** 2; if (x < bd && !taken[[c, r]]) { bd = x; best = [c, r]; } } return best; }
    // Onde o grupo cai se "main" for solto nesta célula: mantém o desenho e desvia do que já está lá.
    function landing(keys, main, to) {
        const taken = {}, out = {}, from = cells[main]; for (const k in cells) if (!keys.includes(k)) taken[cells[k]] = true;
        for (const k of [main, ...keys.filter(k => k !== main)]) {
            const a = cells[k], w = from && a ? [to[0] + a[0] - from[0], to[1] + a[1] - from[1]] : to, p = near(taken, [Math.max(0, Math.min(cols - 1, w[0])), Math.max(0, Math.min(rows - 1, w[1]))]);
            if (p) { out[k] = p; taken[p] = true; }
        }
        return out;
    }
    // Guarda o lugar de quem mudou e também o de quem estava à vista, para ninguém andar sozinho depois.
    function place(changes) { const p = Object.assign({}, pos); for (const k in cells) if (!p[k]) p[k] = cells[k]; pos = Object.assign(p, changes); keep(); }
    function keep() { const on = items.map(i => i.key), p = {}; for (const k in pos) if (on.includes(k) || k[0] === ":" || !items.length) p[k] = pos[k]; pos = p; file.setText(JSON.stringify({ pos: p })); }
    function tidy(by) {
        const ext = i => i.folder ? "" : (i.name.match(/\.[^.]+$/) ?? ["."])[0].toLowerCase(), L = items.filter(i => !i.fixed);
        L.sort((a, b) => (b.folder === true) - (a.folder === true) || (by === "type" ? ext(a).localeCompare(ext(b)) : 0) || a.name.localeCompare(b.name, "pt-BR", { numeric: true }));
        pos = {}; pos = layout([...fixed, ...L].map(i => i.key)); keep();
    }
    FileView { id: file; path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/duck-shell/desktop.json"; blockLoading: true; printErrors: false; onLoaded: try { d.pos = JSON.parse(text()).pos ?? {}; } catch (e) {} }

    // ---- ações
    function make(isFolder, to) {
        if (!Store.data.deskIcons) Store.data.deskIcons = true;
        const n = Files.make(Files.desktop, isFolder); if (!n) return;
        if (Windows.list.some(w => w.here && !w.minimized) && !Windows.kwin.showingDesktop) Windows.toggleDesktop();
        folder.refresh(); if (to) place(landing([n], n, to)); sel = [n]; naming = n;
    }
    function rename(k, name) {
        const it = item(k); if (!it) return ""; const why = Files.rename(it.path, name); if (why) return why;
        const n = name.trim(); if (n !== k) { const p = cells[k]; folder.refresh(); if (p) place({ [n]: p }); sel = [n]; }
        naming = ""; return "";
    }
    readonly property var chosen: sel.map(item).filter(i => i && !i.fixed)
    function copy(cutting) { if (chosen.length) Files.copy(chosen.map(i => i.path), cutting); }
    function paste(dir, to) { want = dir ? null : to ?? null; Files.paste(dir ?? Files.desktop); }
    function trash(keys) { const L = (keys ?? sel).map(item).filter(i => i && !i.fixed); if (L.length) Files.trash(L.map(i => i.path)); }
    Connections {
        target: Files
        function onCutChanged() { d.cut = Files.cut(); }
        function onDone(names, dir) { if (dir !== Files.desktop) return; folder.refresh(); const to = d.want; d.want = null; if (to && names.length) d.place(d.landing(names, names[0], to)); d.sel = names; }
    }
    function jobTitle(j) { return (j.move ? qsTr("Movendo %1") : qsTr("Copiando %1")).arg(j.count > 1 ? qsTr("%1 itens").arg(j.count) : j.name); }
    function jobNote(j) { return j.total ? qsTr("%1 de %2").arg(Disks.size(Math.min(j.done, j.total))).arg(Disks.size(j.total)) : qsTr("Preparando"); }
    function trashUrls(urls) { Files.trash(urls.map(u => decodeURIComponent(String(u).replace("file://", "")))); }
    property bool emptying: false
    function empty() { trashFull ? emptying = true : Ui.say("trash", qsTr("A lixeira já está vazia")); }

    // ---- abrir. O app certo é escolhido pelo sistema, e roda separado do shell.
    readonly property var apart: ["systemd-run", "--user", "--scope", "--quiet", "--collect", "--slice=app.slice", "gio"]
    property var doubts: [] // atalhos esperando a pessoa dizer se confia (Trust.qml)
    function open(path) {
        const s = path.endsWith(".desktop") ? Files.shortcut(path) : null;
        if (s?.command && !s.trusted) doubts = [...doubts.filter(d => d.path !== path), s];
        else openC.createObject(d, { command: [...apart, s?.trusted ? "launch" : "open", path] }); // um atalho sem comando abre como texto
    }
    function trust() { const s = doubts[0]; if (!s) return; doubts = doubts.slice(1); Files.trust(s.id); open(s.path); } // se o arquivo mudou enquanto a pergunta estava na tela, pergunta de novo
    function openItem(i) { i.disk ? Disks.open(i.disk) : open(i.path); }
    function show(path) { Quickshell.execDetached(["sh", "-c", 'busctl --user call org.freedesktop.FileManager1 /org/freedesktop/FileManager1 org.freedesktop.FileManager1 ShowItems ass 1 "$1" "" || gio open "$(dirname "$2")"', "sh", "file://" + path.split("/").map(encodeURIComponent).join("/"), path]); }
    // Um para cada arquivo: num só, abrir o segundo interrompia o primeiro.
    Component { id: openC; Process { running: true; onExited: code => { if (code) Ui.say("info", qsTr("Nenhum app instalado abre isto")); destroy(); } } }
}
