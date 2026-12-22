pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Duck

// Todas as escolhas da pessoa, num arquivo só.
Singleton {
    readonly property alias data: adapter
    // O que vem de fábrica, para o "Voltar ao padrão".
    readonly property var factory: ({ welcomed: false, language: "", dark: false, accent: "#a3213f", glass: 0.74, night: false, nightTemp: 4300, motion: 1, buttons: "icons", buttonSide: "right", iconSize: 52, dockHide: "never", dockNames: false, wallpaper: "", deskIcons: true, deskPlaces: true, deskDisks: true, diskOpen: false, terminal: "", blankAfter: 5, suspendAfter: 0, askPassword: true, powerKey: "ask" })
    function speak() { Lang.use(adapter.language, Qt.resolvedUrl("lang")); }
    Component.onCompleted: speak()
    Connections { target: adapter; function onLanguageChanged() { speak(); } }
    function same(keys) { return keys.every(k => String(adapter[k]) === String(factory[k])); }
    function restore(keys) { keys.forEach(k => adapter[k] = factory[k]); }
    // Um arquivo estragado (falta de luz, disco cheio, edição à mão) não pode apagar as escolhas da pessoa: volta a última cópia boa.
    // Um valor que não faz sentido volta sozinho ao de fábrica, sem mexer nos outros.
    readonly property var limits: ({ glass: [.3, 1], nightTemp: [2500, 6000], motion: [0, 3], iconSize: [24, 128], blankAfter: [0, 1440], suspendAfter: [0, 1440] })
    readonly property var allowed: ({ buttons: ["icons", "dots"], buttonSide: ["right", "left"], dockHide: ["never", "max", "auto"], powerKey: ["ask", "suspend", "off", "none"] })
    readonly property var lists: ["appKeys", "pinned", "order"]
    function parse(t) { try { const o = JSON.parse(t); return o && typeof o === "object" && !Array.isArray(o) ? o : null; } catch (e) { return null; } }
    function fits(k, v) {
        if (lists.includes(k)) return Array.isArray(v) && v.every(x => typeof x === "string");
        if (!(k in factory)) return true;
        if (typeof v !== typeof factory[k]) return false;
        return limits[k] ? v >= limits[k][0] && v <= limits[k][1] : allowed[k] ? allowed[k].includes(v) : k === "language" ? /^([a-z]{2,3}_[A-Z]{2})?$/.test(v) : k === "accent" ? /^#[0-9a-f]{6}$/i.test(v) : true;
    }
    function save() { file.writeAdapter(); keep.restart(); }
    property bool ready: false
    function check(sure) {
        const o = parse(file.text());
        if (!o && ready && sure !== true) { again.restart(); return; } // quem grava por fora esvazia o arquivo antes de preencher; espera assentar
        again.stop(); ready = true;
        if (!o) {
            const old = spare.text();
            if (parse(old)) { console.warn("settings.json estragado; voltou a cópia"); file.setText(old); file.reload(); }
            else { console.warn("settings.json vazio e sem cópia; gravou as escolhas atuais"); file.writeAdapter(); }
            return;
        }
        if (o.welcomed && !("language" in o)) { adapter.language = "pt_BR"; Qt.callLater(save); } // escolhas de quando o shell só existia em português
        const bad = Object.keys(o).filter(k => !fits(k, o[k]));
        if (bad.length) { console.warn("settings.json: voltou ao de fábrica:", bad.join(", ")); bad.forEach(k => { if (k in factory) adapter[k] = factory[k]; }); Qt.callLater(save); }
        else keep.restart();
    }
    Timer { id: again; interval: 700; onTriggered: { file.reload(); check(true); } }
    Timer { id: keep; interval: 3000; onTriggered: { const t = file.text(); if (parse(t) && t !== spare.text()) spare.setText(t); } }
    FileView { id: spare; path: file.path.replace(".json", ".bak.json"); blockLoading: true; printErrors: false }
    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/duck-shell/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: Qt.callLater(save) // uma gravação só quando várias escolhas mudam juntas; gravar pela metade traria de volta valores velhos
        onLoaded: Qt.callLater(check)
        onLoadFailed: ready = true // ainda não existe: primeiro uso
        JsonAdapter {
            id: adapter
            property bool welcomed: false // já passou pelas boas-vindas
            property string language // vazio: o do sistema; ou pt_BR, fr_CA
            property bool dark: false
            property string accent: "#a3213f"
            property real glass: 0.74
            property bool dnd: false
            property bool night: false
            property int nightTemp: 4300 // de 2500 (forte) a 6000 (fraca)
            property real motion: 1 // quanto dura cada animação: 0 não anima, 0.6 rápido, 1.6 lento
            property string buttons: "icons" // botões das janelas: icons | dots
            property string buttonSide: "right" // right | left
            property int iconSize: 52
            property string dockHide: "never" // never | max | auto
            property bool dockNames: false // mostra o título de cada janela aberta
            property string wallpaper // vazio: o que vem com o shell
            property bool deskIcons: true
            property bool deskPlaces: true // Documentos, Downloads e Lixeira na área de trabalho
            property bool deskDisks: true  // pendrives na área de trabalho
            property bool diskOpen: false  // abrir a pasta ao conectar
            property list<string> appKeys: [] // apps com atalho próprio; as teclas ficam com o KWin
            property list<string> pinned: ["org.mozilla.firefox", "firefox", "org.gnome.Nautilus", "org.gnome.Ptyxis", "foot", "org.gnome.TextEditor", "org.gnome.Calculator", "duck-settings"] // só aparecem os que existem
            property list<string> order: []
            property string terminal // vazio: automático
            property real blankAfter: 5 // minutos sem mexer até apagar a tela; 0 é nunca
            property real suspendAfter: 0
            property bool askPassword: true // na volta da tela apagada ou da suspensão
            property string powerKey: "ask" // botão de ligar: ask | suspend | off | none
        }
    }
}
