"use strict";
// Arrastar para o topo maximiza. O KWin só faz isso com o ponteiro a 5 px da barra, mas a janela encosta nela antes:
// quem segura a moldura mais embaixo empurrava e nada acontecia. Aqui vale o empurrão, não a posição do ponteiro.
const PUSH = 8; // quanto o ponteiro passa do ponto em que a janela parou
let win = null, grab = 0, pushing = false;
const soon = new QTimer(); soon.singleShot = true; soon.interval = 0; // o KWin esconde a prévia a cada passo; mostra depois dele
soon.timeout.connect(() => { if (win && pushing) { const a = workspace.clientArea(KWin.MaximizeArea, win); workspace.showOutline(a.x, a.y, a.width, a.height); } });

function check() {
    if (!win) return;
    const area = workspace.clientArea(KWin.MaximizeArea, win), y = workspace.cursorPos.y, stuck = Math.abs(win.frameGeometry.y - area.y) < 2;
    const now = stuck && y < area.y + grab - PUSH;
    if (now && y > area.y + 5) soon.start(); // mais perto que isso, a prévia é do próprio KWin
    else if (pushing && !now) workspace.hideOutline();
    pushing = now;
}
function started(w) {
    const from = workspace.cursorPos.y - w.frameGeometry.y;
    if (!w.move || !w.maximizable || from < 0 || from > 60) return; // só pela moldura; Super + arrastar pega a janela pelo meio
    win = w; grab = from; pushing = false; workspace.cursorPosChanged.connect(check);
}
// Enquanto a janela acompanha o ponteiro, a distância entre os dois diz onde a pessoa segurou.
function stepped(w, g) { if (win === w && g.y > workspace.clientArea(KWin.MaximizeArea, w).y + 1) grab = workspace.cursorPos.y - g.y; }
function finished(w) {
    if (win !== w) return;
    workspace.cursorPosChanged.disconnect(check); check(); win = null;
    if (pushing) { workspace.hideOutline(); w.setMaximize(true, true); }
}
function manage(w) {
    if (!w.normalWindow) return;
    w.interactiveMoveResizeStarted.connect(() => started(w));
    w.interactiveMoveResizeStepped.connect(g => stepped(w, g));
    w.interactiveMoveResizeFinished.connect(() => finished(w));
}
workspace.windowList().forEach(manage);
workspace.windowAdded.connect(manage);
workspace.windowRemoved.connect(w => { if (win === w) { workspace.cursorPosChanged.disconnect(check); workspace.hideOutline(); win = null; } });
