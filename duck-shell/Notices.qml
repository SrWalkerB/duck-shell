pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Avisos dos apps. Ficam na lista até a pessoa dispensar; os novos também aparecem no canto.
Singleton {
    id: root
    readonly property var list: [...server.trackedNotifications.values].reverse()
    readonly property var toasts: list.filter(n => popped.includes(n.id)).slice(0, 4)
    property var popped: []
    property var times: ({})
    property bool unread: false
    property date now: new Date()
    function hide(n) { popped = popped.filter(i => i !== n.id); if (n.transient) n.expire(); }
    function life(n) { const t = n?.expireTimeout ?? 0; return t > 0 ? Math.max(1500, t < 1000 ? t * 1000 : t) : 6000; } // o Quickshell entrega em segundos ou em milésimos, conforme a versão
    function clear() { list.forEach(n => n.dismiss()); }
    function when(n) { const m = Math.floor((now - (times[n.id] ?? now)) / 60000); return m < 1 ? qsTr("agora") : m < 60 ? qsTr("há %1 min").arg(m) : m < 1440 ? qsTr("há %1 h").arg(Math.floor(m / 60)) : qsTr("há %1 d").arg(Math.floor(m / 1440)); }
    function app(n) { return Apps.find(n.desktopEntry) ?? Apps.find(n.appName); }
    function image(n) { return n.image || (n.appIcon ? Quickshell.iconPath(n.appIcon, true) : "") || Quickshell.iconPath(app(n)?.icon ?? "", "preferences-desktop-notification"); }
    onListChanged: if (!list.length) unread = false

    NotificationServer {
        id: server
        keepOnReload: true; persistenceSupported: true
        bodySupported: true; bodyMarkupSupported: true; actionsSupported: true; imageSupported: true
        onNotification: n => {
            n.tracked = true;
            root.times = Object.assign({}, root.times, { [n.id]: new Date() }); root.now = new Date();
            if (Ui.open !== "cal" && !n.transient) root.unread = true;
            if ((Ui.open !== "cal" || n.transient) && (!Store.data.dnd || n.urgency === NotificationUrgency.Critical)) root.popped = [n.id, ...root.popped.filter(i => i !== n.id)];
        }
    }
    Timer { interval: 30000; repeat: true; running: root.list.length > 0; onTriggered: root.now = new Date() }
}
