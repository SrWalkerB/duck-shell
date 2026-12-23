pragma Singleton
import QtQuick
import Quickshell

// Qual painel está aberto, e em qual tela: apps, quick, cal, back ou power.
Singleton {
    id: ui
    readonly property int edge: 12 // folga dos lados, igual na barra e nos painéis
    property string open
    property string page
    property var screen: null
    property bool leaving: false
    // Página aberta na janela de Configurações; vazio quando ela está fechada.
    property string settings
    // Print de tela: vazio, ou o modo que a tela de escolha abre (area, window, screen).
    property string capture
    property bool search: false
    // Menu do botão direito: { items, x, y, screen, up }. items: [{ icon, text, key, bad, off, run }] ou null para um traço.
    property var menu: null
    property var dock: [] // [chave, x do meio] de cada ícone da dock, para os testes acharem onde clicar
    // Mensagem curta no meio da tela, embaixo.
    property var said: null
    function say(icon, text) { said = { icon, text }; quiet.restart(); }
    Timer { id: quiet; interval: 2200; onTriggered: ui.said = null }
    signal raise()
    function clear() { menu = null; search = false; close(); } // o que está aberto por cima seguraria o teclado
    function openSettings(at) { clear(); const was = settings; settings = at || settings || "look"; if (was) raise(); }
    property bool welcome: false
    readonly property var welcomeTitles: ["Boas-vindas", "Welcome", "Bienvenida"]
    signal raiseWelcome()
    function openWelcome() { clear(); if (welcome) raiseWelcome(); else welcome = true; }
    function show(name, on, at) { search = false; menu = null; bye.stop(); leaving = false; screen = on ?? screen ?? Quickshell.screens[0]; page = at ?? ""; open = name; }
    function toggle(name, on, at) { open === name && !leaving && page === (at ?? "") ? close() : show(name, on, at); }
    function close() { if (open) { leaving = true; bye.restart(); } }
    Timer { id: bye; interval: Theme.ms(120) + 1; onTriggered: { ui.open = ""; ui.leaving = false; } }
}
