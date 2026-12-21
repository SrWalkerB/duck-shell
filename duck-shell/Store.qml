pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Todas as escolhas da pessoa, num arquivo só.
Singleton {
    readonly property alias data: adapter
    // O que vem de fábrica, para o "Voltar ao padrão".
    readonly property var factory: ({ dark: false, accent: "#a3213f", glass: 0.74, night: false, nightTemp: 4300, motion: 1, buttons: "icons", buttonSide: "right", iconSize: 52, dockHide: "never", dockNames: false, wallpaper: "", deskIcons: true, deskPlaces: true, terminal: "", blankAfter: 5, suspendAfter: 0, askPassword: true, powerKey: "ask" })
    function same(keys) { return keys.every(k => String(adapter[k]) === String(factory[k])); }
    function restore(keys) { keys.forEach(k => adapter[k] = factory[k]); }
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/duck-shell/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: adapter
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
            property list<string> appKeys: [] // apps com atalho próprio; as teclas ficam com o KWin
            property list<string> pinned: ["org.mozilla.firefox", "org.gnome.Nautilus", "org.gnome.Ptyxis", "foot", "org.gnome.TextEditor", "org.gnome.Calculator", "duck-settings"] // só aparecem os que existem
            property list<string> order: []
            property string terminal // vazio: automático
            property real blankAfter: 5 // minutos sem mexer até apagar a tela; 0 é nunca
            property real suspendAfter: 0
            property bool askPassword: true // na volta da tela apagada ou da suspensão
            property string powerKey: "ask" // botão de ligar: ask | suspend | off | none
        }
    }
}
