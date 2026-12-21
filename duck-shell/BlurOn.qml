import QtQuick
import Quickshell
import Quickshell.Wayland

// Separado porque o Quickshell 0.2 (Fedora 45) não tem o desfoque: sem ele, só este arquivo falha e o vidro fica mais sólido.
Item {
    id: on
    required property var win
    property Item a: null
    property Item b: null
    property Item c: null
    Region {
        id: soft
        Region { item: on.a?.visible ? on.a : null; radius: on.a?.radius ?? 0 }
        Region { item: on.b?.visible ? on.b : null; radius: on.b?.radius ?? 0 }
        Region { item: on.c?.visible ? on.c : null; radius: on.c?.radius ?? 0 }
    }
    Component.onCompleted: { win.BackgroundEffect.blurRegion = soft; Theme.blur = true; }
}
