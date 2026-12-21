// Miniaturas das janelas ao passar o mouse na dock.
let pv = null, pvT;
function thumb(w, W0, H0) { // cópia parada da janela, encolhida para caber em W0 × H0
  const c = w.el.cloneNode(true), s = Math.min(W0 / w.width, H0 / w.height); c.hidden = false; c.inert = true; c.classList.remove('geo'); c.querySelectorAll('[id]').forEach(x => x.removeAttribute('id'));
  c.style.cssText = `width:${w.width}px;height:${w.height}px;transform:translate(${(W0 - w.width * s) / 2}px, ${(H0 - w.height * s) / 2}px) scale(${s});box-shadow:none`;
  return h('div.th', { 'aria-hidden': 'true', style: `width:${W0}px;height:${H0}px` }, c);
}
function closePv(now) {
  clearTimeout(pvT); if (!pv) return; const p = pv; pv = null; p.el.inert = true;
  p.el.animate([{ opacity: 1 }, { opacity: 0, transform: 'translateY(6px)' }], { duration: now ? 1 : D(110), fill: 'forwards' }).onfinish = () => p.el.remove();
}
function openPv(a, pin) {
  clearTimeout(pvT); if (!a.isConnected || !a.ws?.length) return closePv(); if (pv?.a === a) { pv.pin ||= pin; return; }
  const moved = !!pv; closePv(true); tip(); const n = a.ws.length, many = n > 8, tw = Math.round(Math.max(120, Math.min(210, (vw() - 60) / Math.min(n, 4) - 30))), th = Math.round(tw * .6);
  const el = h('div.glass.pv' + (many ? '.list' : ''), { role: 'dialog', 'aria-label': 'Janelas de ' + APPS[a.dataset.app].n, onpointerenter: () => clearTimeout(pvT), onpointerleave: () => { if (!pv?.pin) pvT = setTimeout(closePv, 220); } });
  const put = () => { const r = a.getBoundingClientRect(), k = $('#dock').getBoundingClientRect(); el.style.left = Math.max(12, Math.min(vw() - el.offsetWidth - 12, r.left + r.width / 2 - el.offsetWidth / 2)) + 'px'; el.style.bottom = vh() - k.top + 10 + 'px'; };
  el.append(...a.ws.map(w => {
    const info = w.min ? 'Minimizada' : w.area !== area ? 'Área ' + (w.area + 1) : '', card = h('div.pc' + (w === act() ? '.on' : ''), {},
      h('button.pcb', { 'aria-label': w.title + (info && ', ' + info), onclick: () => { closePv(); focusW(w); } }, h('span.pct2', {}, img(APPS[w.app].icon, 18), h('b.cut', {}, w.title)), !many && thumb(w, tw, th), info && h('small', {}, info)),
      rb('Fechar ' + w.title, 'x', () => { closeW(w); card.remove(); if (el.childElementCount) put(); else closePv(); }, '.t'));
    return card; }));
  document.body.append(el); put(); pv = { a, el, pin };
  if (!moved) el.animate([{ opacity: 0, transform: 'translateY(10px) scale(.97)' }, { opacity: 1, transform: 'none' }], { duration: D(150), easing: 'cubic-bezier(.2,.9,.2,1)' });
}
function dockHover(a) { // entrou ou saiu de um ícone
  clearTimeout(pvT); if (!a) { tip(); if (pv && !pv.pin) pvT = setTimeout(closePv, 220); return; }
  if (panel || overview || mods.length || dockDrag) return; if (S.preview && a.ws?.length) { tip(); if (pv && pv.a !== a) pv.pin = false; pvT = setTimeout(() => openPv(a), pv ? 60 : 240); } else { if (pv) pvT = setTimeout(closePv, 60); tip(a); }
}
addEventListener('pointerdown', e => { if (pv && !pv.el.contains(e.target) && !pv.a.contains(e.target)) closePv(); }, true);
