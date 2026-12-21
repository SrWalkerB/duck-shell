import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Duck

// Ninguém mexe no computador: a tela escurece, apaga, pede a senha na volta e, se a pessoa quiser, o computador suspende.
// Um filme ou uma chamada seguram tudo: o KWin desconta os pedidos feitos pela janela, e Power os feitos por fora.
Scope {
    id: idle
    readonly property var now: [screenOff.idle, sleep.idle] // para os testes
    Connections { target: Power; function onWoke() { screenOff.restart(); sleep.restart(); Power.screens(true); } }

    IdleTimer { id: screenOff; running: !Power.keepScreen; seconds: Store.data.blankAfter * 60; onIdleChanged: if (!idle) Power.screens(true) }
    // Cinco segundos escurecendo dão tempo de mexer no mouse antes de a senha ser pedida.
    Timer { running: screenOff.idle; interval: 5000; onTriggered: { if (Store.data.askPassword) Session.lock(true); Power.screens(false); } }
    LazyLoader {
        active: screenOff.idle
        component: Variants {
            model: Quickshell.screens
            PanelWindow {
                required property var modelData
                screen: modelData
                WlrLayershell.namespace: "duck-dim"; WlrLayershell.layer: WlrLayer.Overlay
                anchors { top: true; bottom: true; left: true; right: true }
                exclusionMode: ExclusionMode.Ignore; color: "transparent"; mask: Region {}
                Rectangle { anchors.fill: parent; color: "#000"; opacity: 0; NumberAnimation on opacity { to: .8; duration: 4500; easing.type: Easing.InOutQuad } }
            }
        }
    }

    IdleTimer { id: sleep; running: !Power.keepAwake; seconds: Store.data.suspendAfter * 60 }
    // Se uma atualização do sistema estiver segurando, tenta de novo a cada minuto.
    Timer { running: sleep.idle; interval: 60000; repeat: true; triggeredOnStart: true; onTriggered: Session.run("systemctl", "suspend", "--check-inhibitors=yes") }

    // Sem isto o sistema desligaria na hora em que o botão fosse apertado.
    Process { running: true; command: ["systemd-inhibit", "--what=handle-power-key", "--who=Duck Shell", "--why=O shell cuida do botão de ligar", "--mode=block", "sleep", "infinity"] }
}
