// Quando a dock aparece. S.hide: 'never' sempre visível, 'max' some com janela maximizada, 'auto' só com o mouse embaixo.
const HIDE = [['never', 'Sempre'], ['max', 'Some com janela maximizada'], ['auto', 'Só com o mouse embaixo']];
function dockPeek() {
  const k = $('#dock'); let t, want = false, y = 0, kb = false; // kb: a pessoa está andando com Tab
  const busy = () => dockDrag || pv || (panel && k.contains(panel.a)) || (kb && k.contains(document.activeElement));
  const go = (v, ms) => { if (v === want) return; want = v; clearTimeout(t); t = setTimeout(() => { if (!v && busy()) { want = true; return; } peek = v; dockAway(); if (!v) tip(); }, ms); };
  const near = () => y > innerHeight - (peek ? k.offsetHeight + 26 : 4);
  addEventListener('pointermove', e => { y = e.clientY; kb = false; if (S.hide !== 'never') go(near() || (peek && !!busy()), near() ? 90 : 320); }); // a pequena espera evita abrir e fechar sem querer
  document.documentElement.addEventListener('pointerleave', () => { if (S.hide !== 'never' && y < innerHeight - 40) go(false, 320); });
  addEventListener('keydown', e => { if (e.key === 'Tab') kb = true; }, true);
  k.addEventListener('focusin', () => { if (kb && S.hide !== 'never') go(true, 0); }); k.addEventListener('focusout', () => setTimeout(() => { if (S.hide !== 'never' && !near() && !busy()) go(false, 200); }));
  k.addEventListener('contextmenu', e => { // botão direito fora dos ícones
    if (e.target.closest('.di[data-app]')) return; e.preventDefault(); const f = g => () => { closePanel(); g(); };
    openPanel('dockopt', k, h('div.menu', { style: 'width:290px' }, h('p.dim', { style: 'padding:6px 12px 2px' }, 'Mostrar a dock'), HIDE.map(([v, n]) => mi(n, null, f(() => set('hide', v)), { pick: S.hide === v })), h('span.sep'), mi('Configurações da dock', 'gear', f(() => openSet('Dock')))), { label: 'Opções da dock' });
  });
}
