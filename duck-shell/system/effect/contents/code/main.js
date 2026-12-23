"use strict";
// Animações das janelas do Duck Shell. Tempos em docs/architecture.md; a velocidade vem das Configurações.
// Só mexe em posição, tamanho e transparência, e todas podem ser interrompidas no meio.
const OPEN = 200, CLOSE = 150, MINIMIZE = 250, STRETCH = 200;
const Curve = QEasingCurve, live = new Map(); // janela → { open, minimize, restore, stretch }

function state(w) { let s = live.get(w); if (!s) live.set(w, s = {}); return s; }
function stop(s, ...names) { for (const n of names) if (s[n]) { cancel(s[n]); delete s[n]; } }
function busy() { return effects.hasActiveFullScreenEffect || effects.animationTimeFactor === 0; }
// Painéis, dock e avisos são janelas do quickshell sem moldura e já têm a animação deles.
function ours(w) { return w.windowClass.startsWith("quickshell ") && !w.hasDecoration; }
function normal(w) { return w.managed && !w.popupWindow && !w.lockScreen && !w.outline && (w.normalWindow || w.dialog) && !ours(w); }
function run(w, duration, curve, animations) {
    w.setData(Effect.WindowForceBlurRole, true); // quem tem vidro continua com ele durante o movimento
    return animate({ window: w, duration: animationTime(duration), curve, animations });
}
// Movimento que leva a janela do retângulo a ao retângulo b, visto de onde ela está agora (g).
function between(g, a, b) {
    const size = r => ({ value1: r.width, value2: r.height }), at = r => ({ value1: r.x + r.width / 2 - g.x - g.width / 2, value2: r.y + r.height / 2 - g.y - g.height / 2 });
    return [{ type: Effect.Size, from: size(a), to: size(b) }, { type: Effect.Translation, from: at(a), to: at(b) }];
}

// App travado: a pergunta do KWin fica invisível, porque o shell faz a dele (Frozen.qml).
function killer(w) { return w.windowClass.includes("kwin_killer_helper"); }
function added(w) {
    if (killer(w)) { set({ window: w, duration: 1, type: Effect.Opacity, to: 0 }); return; }
    if (busy() || !normal(w) || !w.visible || effect.isGrabbed(w, Effect.WindowAddedGrabRole)) return;
    state(w).open = run(w, OPEN, Curve.OutCubic, [{ type: Effect.Scale, from: .9 }, { type: Effect.Opacity, from: 0 }]);
}
function closed(w) {
    if (killer(w)) return;
    const s = state(w); live.delete(w);
    if (busy() || !normal(w) || !w.visible || w.skipsCloseAnimation || effect.isGrabbed(w, Effect.WindowClosedGrabRole)) return;
    stop(s, "open", "stretch");
    run(w, CLOSE, Curve.OutCubic, [{ type: Effect.Scale, to: .92 }, { type: Effect.Opacity, to: 0 }]);
}

// ---- minimizar: vai até o ícone na dock. Sem ícone, encolhe no lugar.
function icon(w) {
    const i = w.iconGeometry, g = w.geometry;
    return i.width > 0 ? i : { x: g.x + g.width * .2, y: g.y + g.height * .2, width: g.width * .6, height: g.height * .6 };
}
function minimized(w) {
    if (busy() || !normal(w)) return;
    const s = state(w), go = w.minimized ? "minimize" : "restore", back = w.minimized ? "restore" : "minimize";
    stop(s, "open", "stretch");
    // Mudou de ideia no meio do caminho: volta de onde está.
    if (s[back] && redirect(s[back], Effect.Backward)) return;
    if (s[go] && redirect(s[go], Effect.Forward)) return;
    stop(s, back, go);
    const g = w.geometry, i = icon(w);
    s[go] = w.minimized
        ? run(w, MINIMIZE, Curve.InOutQuad, [...between(g, g, i), { type: Effect.Opacity, from: 1, to: 0, curve: Curve.InQuart }])
        : run(w, MINIMIZE, Curve.OutCubic, [...between(g, i, g), { type: Effect.Opacity, from: 0, to: 1, curve: Curve.OutQuart }]);
}

// ---- maximizar e encaixar: estica do lugar antigo até o novo
function snapped(w, r) { // ocupa a tela de ponta a ponta, ou metade dela encostada na lateral
    const a = w.screen.geometry, near = (x, y) => Math.abs(x - y) < 3, left = near(r.x, a.x), right = near(r.x + r.width, a.x + a.width);
    return (left && right) || ((left || right) && near(r.width, a.width / 2));
}
function reshaped(w, old) {
    const g = w.geometry, same = g.width === old.width && g.height === old.height; if (same && g.x === old.x && g.y === old.y) return;
    if (busy() || !normal(w) || !w.visible || w.move || w.resize || w.fullScreen || !old.width) return;
    const s = state(w); if (s.open) return; // o app ainda está escolhendo o tamanho com que abre
    if (same ? !snapped(w, g) || !snapped(w, old) : !snapped(w, g) && !snapped(w, old)) return; // mudança feita pelo próprio app; de uma metade para a outra só muda o lugar
    stop(s, "stretch");
    s.stretch = run(w, STRETCH, Curve.OutCubic, between(g, old, g));
}

function manage(w) {
    w.minimizedChanged.connect(() => minimized(w));
    w.windowFrameGeometryChanged.connect((x, old) => reshaped(w, old));
}
for (const w of effects.stackingOrder) manage(w);
effects.windowAdded.connect(w => { manage(w); added(w); });
effects.windowClosed.connect(closed);
effect.animationEnded.connect(w => { w.setData(Effect.WindowForceBlurRole, null); const s = live.get(w); if (s) live.set(w, {}); });
// Outro efeito assumiu a janela: sai da frente.
effects.windowDataChanged.connect((w, role) => { if (role === Effect.WindowAddedGrabRole && effect.isGrabbed(w, role)) stop(state(w), "open"); });
