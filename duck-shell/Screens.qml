pragma Singleton
import QtQuick
import Quickshell
import Duck

// Trocar a resolução com volta: se ninguém confirmar em 15 segundos, a tela volta ao que era.
Singleton {
    id: s
    property var trial: null // { name, mode, scale }: como estava antes
    property int left: 0
    function hz(v) { return `${Math.round(v * 100) / 100} Hz`.replace(".", Qt.locale(Lang.locale).decimalPoint); }
    // Resoluções sem repetir, da maior para a menor, e as taxas de cada uma.
    function sizes(d) { const seen = {}; return d.modes.map((m, i) => Object.assign({ i }, m)).filter(m => !m.gone).sort((a, b) => b.width * b.height - a.width * a.height || b.hz - a.hz).filter(m => { const k = m.width + "x" + m.height; if (seen[k]) return false; seen[k] = true; return true; }).map(m => [m.width + "x" + m.height, `${m.width} × ${m.height}` + (m.best ? qsTr(" (ideal)") : "")]); }
    function rates(d) { const n = d.modes[d.mode], seen = {}; return !n ? [] : d.modes.map((m, i) => [i, m]).filter(x => !x[1].gone && x[1].width === n.width && x[1].height === n.height).sort((a, b) => b[1].hz - a[1].hz).filter(x => { const k = hz(x[1].hz); if (seen[k]) return false; seen[k] = true; return true; }).map(x => [x[0], hz(x[1].hz)]); }
    function scales(d) { const l = [1, 1.25, 1.5, 1.75, 2]; if (!l.some(v => Math.abs(v - d.scale) < .01)) l.push(d.scale); return l.sort((a, b) => a - b).map(v => [v, Math.round(v * 100) + "%"]); }
    function setSize(d, key) { let best = -1; d.modes.forEach((m, i) => { if (!m.gone && m.width + "x" + m.height === key && (best < 0 || m.hz > d.modes[best].hz)) best = i; }); if (best >= 0) setMode(d, best); }
    function setMode(d, i) { attempt(d); Displays.setMode(d.name, i); }
    function setScale(d, v) { attempt(d); Displays.setScale(d.name, v); }
    function attempt(d) { if (!trial) trial = { name: d.name, mode: d.mode, scale: d.scale }; left = 15; count.restart(); }
    function keep() { trial = null; count.stop(); }
    function back() { const t = trial; if (!t) return; keep(); const d = Displays.list.find(x => x.name === t.name); if (!d) return; if (d.mode !== t.mode) Displays.setMode(t.name, t.mode); if (d.scale !== t.scale) Displays.setScale(t.name, t.scale); }
    Timer { id: count; interval: 1000; repeat: true; onTriggered: if (--s.left <= 0) s.back() }
    Connections { target: Displays; function onFailed(why) { s.keep(); Ui.say("screen", why); } }
}
