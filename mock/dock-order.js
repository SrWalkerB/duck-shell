// Ordem dos ícones da dock. S.order guarda "chave:app"; a chave é o app, ou a janela quando a dock não junta janelas.
let dockDrag = null;
const ordKey = l => l[0] + ':' + l[1];
function sortDock(list) { // quem nunca foi arrastado fica depois, na ordem natural
  const app = s => s.slice(s.lastIndexOf(':') + 1), rank = l => { const p = S.order.indexOf(ordKey(l)), q = p < 0 ? S.order.findIndex(s => app(s) === l[1]) : p; return q < 0 ? 1e4 : q; };
  return S.order.length ? list.map((l, i) => [rank(l), i, l]).sort((a, b) => a[0] - b[0] || a[1] - b[1]).map(x => x[2]) : list;
}
const dockKeys = () => [...items].map(([k, el]) => [el.offsetLeft, k + ':' + el.dataset.app]).sort((a, b) => a[0] - b[0]).map(x => x[1]);
function saveOrder(vis) { // só troca de lugar o que está visível; o resto continua onde estava
  const live = s => !/^w\d+:/.test(s) || W.some(w => s === `w${w.id}:${w.app}`), old = [...new Set(S.order.map(s => live(s) ? s : s.replace(/^w\d+:(.+)$/, '$1:$1')))], on = new Set(vis), full = [...old, ...vis.filter(s => !old.includes(s))];
  let i = 0; S.order = full.map(s => on.has(s) ? vis[i++] : s);
}
function moveDock(el, to) { // põe o ícone na posição "to" e desliza os outros
  const k = $('#dock'), vis = dockKeys(), me = [...items].find(x => x[1] === el), key = me[0] + ':' + el.dataset.app, from = vis.indexOf(key); to = Math.max(0, Math.min(vis.length - 1, to)); if (from === to) return;
  const was = new Map([...items.values()].filter(x => x !== el || !dockDrag).map(x => [x, x.getBoundingClientRect().left])); vis.splice(from, 1); vis.splice(to, 0, key); saveOrder(vis); renderDock();
  const base = k.getBoundingClientRect().left; was.forEach((x, o) => { o._slide?.cancel(); const d = x - base - o.offsetLeft; if (Math.abs(d) > 1) o._slide = o.animate([{ transform: `translateX(${d}px)` }, { transform: 'none' }], { duration: D(190), easing: 'cubic-bezier(.2,.8,.2,1)' }); });
}
function dockDown(ev, el) {
  el._dragged = false; if (ev.button || overview) return; const x0 = ev.clientX, y0 = ev.clientY, grab = x0 - el.getBoundingClientRect().left, before = [...S.order]; let on = false;
  const left = () => $('#dock').getBoundingClientRect().left + el.offsetLeft;
  const move = e => {
    if (!on) { if (Math.hypot(e.clientX - x0, e.clientY - y0) < 6) return; on = true; el._dragged = true; dockDrag = el; closePanel(true); closePv(true); tip(); el.classList.add('drag'); $('#dock').classList.add('sorting'); }
    const mid = e.clientX - grab + el.offsetWidth / 2 - $('#dock').getBoundingClientRect().left, others = [...items.values()].filter(x => x !== el); half = el.offsetWidth / 2;
    moveDock(el, others.filter(x => x.offsetLeft - (x.offsetLeft > el.offsetLeft ? el.offsetWidth + 8 : 0) + x.offsetWidth / 2 + half < mid).length); // troca ao passar de meio ícone
    const L = $('#dock').getBoundingClientRect().left, end = Math.max(...[...items.values()].map(x => x.offsetLeft + x.offsetWidth)), min = Math.min(...[...items.values()].map(x => x.offsetLeft)), x = Math.max(L + min - 6, Math.min(L + end - el.offsetWidth + 6, e.clientX - grab)); // não sai da parte dos apps
    el.style.transform = `translate(${x - left()}px,${Math.max(-14, Math.min(6, (e.clientY - y0) * .25))}px)`;
  };
  const end = e => {
    removeEventListener('pointermove', move); removeEventListener('pointerup', end); removeEventListener('pointercancel', end); removeEventListener('keydown', esc, true); if (!on) return;
    const x = el.getBoundingClientRect().left; if (e.type !== 'pointerup') { S.order = before; } dockDrag = null; el.style.transform = ''; el.classList.remove('drag'); $('#dock').classList.remove('sorting'); apply();
    el.animate([{ transform: `translateX(${x - left()}px)` }, { transform: 'none' }], { duration: D(170), easing: 'ease-out' });
  };
  const esc = e => { if (on && e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); end(e); } };
  addEventListener('pointermove', move); addEventListener('pointerup', end); addEventListener('pointercancel', end); addEventListener('keydown', esc, true);
}
function dockKey(e, el) { // Ctrl + Shift + setas, para quem usa o teclado
  const d = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (!d || !e.ctrlKey || !e.shiftKey) return; e.preventDefault(); const me = [...items].find(x => x[1] === el);
  moveDock(el, dockKeys().indexOf(me[0] + ':' + el.dataset.app) + d); apply(); el.focus();
}
