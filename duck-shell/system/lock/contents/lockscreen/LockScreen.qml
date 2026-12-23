import QtQuick

// Tela de bloqueio. Quem tranca a sessão e confere a senha é o KWin; aqui fica só o visual.
Item {
    id: root
    property bool viewVisible: false // o kscreenlocker procura por estes nomes
    property string notification
    signal clearPassword()
    signal notificationRepeated()
    implicitWidth: 1280; implicitHeight: 720

    readonly property color accent: "#a3213f"
    readonly property string face: "Inter"
    property string pending // digitada e ainda não entregue: o sistema segura uns 2 s depois de um erro e demora um instante ao bloquear
    property bool ready: false // o sistema está esperando a senha. Entregue antes disso, ele a joga fora
    property bool checking: false
    property string message
    property string said // o que o sistema disse, como "a senha vence em 5 dias"
    property bool blocked: false // muitas senhas erradas: por uns minutos nem a certa abre
    property bool leaving: false

    function submit() { if (!field.text) return; pending = field.text; field.text = ""; message = ""; checking = true; send(); }
    function send() { if (!ready || !pending) return; const p = pending; pending = ""; ready = false; authenticator.respond(p); }
    function asked() { if (checking && !pending) checking = false; ready = true; send(); }
    function heard(text) {
        if (!text) return;
        said = said ? said + " " + text : text; const m = said.match(/\((\d+) /);
        if (m) { blocked = true; said = "Muitas senhas erradas. Espere %1 min e tente de novo.".replace("%1", m[1]); }
    }
    Connections {
        target: authenticator
        function onPromptForSecretChanged() { if (authenticator.promptForSecret) Qt.callLater(root.asked); } // o aviso chega um instante antes de ele aceitar a resposta
        function onInfoMessageChanged() { root.heard(authenticator.infoMessage); }
        function onErrorMessageChanged() { root.heard(authenticator.errorMessage); }
        function onFailed(kind) {
            if (kind) return;
            root.ready = false; root.said = ""; root.blocked = false; authenticator.startAuthenticating();
            if (root.pending) return;
            root.checking = false; root.message = "Senha errada. Tente de novo."; shake.restart(); field.forceActiveFocus();
        }
        function onSucceeded() { authenticator.stopAuthenticating(); root.leaving = true; quit.start(); }
    }
    Timer { interval: 1000; repeat: true; running: !root.leaving; triggeredOnStart: true; onTriggered: authenticator.startAuthenticating() } // mantém a conferência pronta
    Timer { id: quit; interval: 260; onTriggered: Qt.quit() }
    Component.onCompleted: { field.forceActiveFocus(); if (authenticator.promptForSecret) ready = true; }

    Rectangle { anchors.fill: parent; color: "#2a1a22" }
    Item {
        anchors.fill: parent
        scale: root.leaving ? 1.05 : 1; opacity: root.leaving ? 0 : 1
        Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.InCubic } }
        Behavior on opacity { NumberAnimation { duration: 240 } }
        Image { anchors.fill: parent; source: "wallpaper.jpg"; fillMode: Image.PreserveAspectCrop; sourceSize.width: Math.min(2560, root.width) }
        Rectangle { anchors.fill: parent; color: "#5c280812" }

        Column {
            id: top
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * .12; spacing: 14
            property real shown: 0
            opacity: shown; transform: Translate { y: -30 * (1 - top.shown) }
            NumberAnimation on shown { to: 1; duration: 420; easing.type: Easing.OutCubic }
            Text { id: time; anchors.horizontalCenter: parent.horizontalCenter; color: "#fff"; font { family: root.face; pixelSize: Math.max(72, Math.min(148, root.height * .13)); weight: Font.DemiBold; letterSpacing: -3 } }
            Text { id: date; anchors.horizontalCenter: parent.horizontalCenter; color: "#fff"; font { family: root.face; pixelSize: 22; weight: Font.Medium } }
        }
        Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: { const n = new Date(), pt = Qt.locale("pt_BR"); time.text = Qt.formatTime(n, "HH:mm"); date.text = pt.toString(n, "dddd, d 'de' MMMM"); } }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * .89 - height; spacing: 18
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 84; height: 84; radius: 42; color: root.accent; border { width: 3; color: "#66ffffff" }
                Text { anchors.centerIn: parent; text: kscreenlocker_userName.charAt(0).toUpperCase(); color: "#fff"; font { family: root.face; pixelSize: 36; weight: Font.DemiBold } }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: kscreenlocker_userName; color: "#fff"; font { family: root.face; pixelSize: 17; weight: Font.DemiBold } }
            Row {
                id: line
                spacing: 10
                SequentialAnimation { id: shake; NumberAnimation { target: line; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 } NumberAnimation { target: line; property: "anchors.horizontalCenterOffset"; to: 10; duration: 80 } NumberAnimation { target: line; property: "anchors.horizontalCenterOffset"; to: -6; duration: 70 } NumberAnimation { target: line; property: "anchors.horizontalCenterOffset"; to: 0; duration: 60 } }
                anchors.horizontalCenter: parent.horizontalCenter
                Rectangle {
                    width: 340; height: 46; radius: 14; color: "#f2fffdfb"; border { width: 2; color: root.message ? "#d3304a" : root.accent }
                    TextInput {
                        id: field
                        anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                        verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true
                        echoMode: TextInput.Password; color: "#33191c"; selectionColor: root.accent; font { family: root.face; pixelSize: 15 }
                        onAccepted: root.submit(); onTextEdited: root.message = ""
                        Keys.onEscapePressed: text = ""
                        Text { anchors.verticalCenter: parent.verticalCenter; visible: !field.text; text: root.checking ? "Conferindo…" : "Senha"; color: "#6d4a51"; font: field.font }
                    }
                }
                Rectangle {
                    width: 46; height: 46; radius: 14; color: go.containsMouse ? Qt.darker(root.accent, 1.14) : root.accent
                    Accessible.role: Accessible.Button; Accessible.name: "Entrar"
                    Image { anchors.centerIn: parent; width: 20; height: 20; sourceSize: Qt.size(40, 40); source: "arrow.svg" }
                    MouseArea { id: go; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.submit() }
                }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; width: 400; height: 20; horizontalAlignment: Text.AlignHCenter; text: root.blocked ? root.said : root.message || root.said || root.notification; color: "#fff"; font { family: root.face; pixelSize: 14; weight: Font.Medium } }
        }
    }
}
