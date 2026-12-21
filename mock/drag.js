// Grade da área de trabalho, seleção de vários itens e arrastar. Quem recebe itens tem el._drop = pasta (ou função que devolve a pasta).
const CELL = { w: 108, h: 108 };
let POS = {}; // lugar dos atalhos fixos na grade; o dos outros itens fica em e[5] = [coluna, linha]
const posOf = k => typeof k === 'string' ? POS[k] : k[5], setPos = (k, p) => { if (typeof k === 'string') POS[k] = p; else k[5] = p; };
const gridSize = () => ({ c: Math.max(1, Math.floor((innerWidth - 28) / CELL.w)), r: Math.max(1, Math.floor((innerHeight - (S.hide === 'auto' ? 72 : 158)) / CELL.h)) });
function freeCell(taken, [c, r], g) { // a célula livre mais perto
  let best = null, bd = 1e9; for (let x = 0; x < g.c; x++) for (let y = 0; y < g.r; y++) { const d = (x - c) ** 2 + (y - r) ** 2; if (d < bd && !taken.has(x + ',' + y)) { bd = d; best = [x, y]; } } return best;
}
function gridLayout(keys) { // devolve item → célula; o que não couber fica de fora
  const g = gridSize(), at = new Map(), taken = new Set(), put = (k, p) => { at.set(k, p); taken.add(p.join()); };
  if (keys.length > g.c * g.r) taken.add([g.c - 1, g.r - 1].join()); // última célula vira "mais N"
  keys.forEach(k => { const p = posOf(k); if (p && p[0] < g.c && p[1] < g.r && !taken.has(p.join())) put(k, p); });
  keys.forEach(k => { if (at.has(k)) return; for (let c = 0; c < g.c; c++) for (let r = 0; r < g.r; r++) if (!taken.has(c + ',' + r)) { put(k, [c, r]); if (!posOf(k)) setPos(k, [c, r]); return; } });
  return at;
}
function dropCells(keys, main, cell) { // mantém o desenho do grupo e desvia do que já está lá
  const g = gridSize(), lay = gridLayout(deskKeys()), mv = new Set(keys), taken = new Set([...lay].filter(([k]) => !mv.has(k)).map(([, p]) => p.join())), out = new Map(), from = lay.get(main);
  [main, ...keys.filter(k => k !== main)].forEach(k => {
    const a = lay.get(k), w = from && a ? [cell[0] + a[0] - from[0], cell[1] + a[1] - from[1]] : cell, p = freeCell(taken, [Math.max(0, Math.min(g.c - 1, w[0])), Math.max(0, Math.min(g.r - 1, w[1]))], g);
    if (p) { out.set(k, p); taken.add(p.join()); } }); return out;
}
function tidy(by) {
  const kind = e => e[2] ? '0' : '1' + (by === 'type' ? (e[0].match(/\.[^.]+$/) || [''])[0].toLowerCase() : '');
  FS[DESK].sort((a, b) => kind(a).localeCompare(kind(b)) || a[0].localeCompare(b[0], 'pt-BR', { numeric: true })); FS[DESK].forEach(e => { e[5] = null; }); POS = {}; fsChanged();
}
const dropAt = (x, y) => { for (let el = document.elementFromPoint(x, y); el; el = el.parentElement) { if (el._drop) return el; if (el.classList.contains('win')) return null; } return null; };

function startDrag(ev, V, main, keys) { // chamado no clique; só vira arrasto depois de 6 px
  const x0 = ev.clientX, y0 = ev.clientY, dir = V.dir(); let on = false, ghosts = [], layer, over = null, marks = [], cells = null;
  const clear = () => { over?.classList.remove('drop'); over = null; marks.forEach(m => m.remove()); marks = []; cells = null; };
  function begin() {
    on = true; closePanel(); layer = h('div', { id: 'dragLayer' }); document.body.append(layer);
    keys.forEach(k => { const el = V.els.get(k); if (!el) return; const r = el.getBoundingClientRect(), c = el.cloneNode(true); c.className = 'fi ghost' + (V.grid ? ' desk' : ''); c.style.cssText = `left:${r.left}px;top:${r.top}px;width:${r.width}px`; layer.append(c); el.classList.add('moving'); ghosts.push([k, r, c]); });
  }
  function move(e) {
    if (!on) { if (Math.hypot(e.clientX - x0, e.clientY - y0) < 6) return; begin(); }
    layer.style.transform = `translate(${e.clientX - x0}px,${e.clientY - y0}px)`;
    const t = dropAt(e.clientX, e.clientY), zone = t?.classList.contains('ws'), k0 = t && V.keyOf(t); clear();
    if (!t || keys.includes(k0)) return; over = t; if (!zone) { t.classList.add('drop'); return; }
    const b = spaces[area].deskView.host.getBoundingClientRect(), g = ghosts.find(x => x[0] === main), m = g[1], cx = m.left + m.width / 2 + e.clientX - x0 - b.left, cy = m.top + m.height / 2 + e.clientY - y0 - b.top;
    cells = dropCells(keys, main, [Math.floor(cx / CELL.w), Math.floor(cy / CELL.h)]);
    marks = [...cells.values()].map(p => h('i.cell', { style: `left:${p[0] * CELL.w}px;top:${p[1] * CELL.h}px` })); spaces[area].deskView.host.append(...marks);
  }
  function stop(e) {
    removeEventListener('pointermove', move); removeEventListener('pointerup', up); removeEventListener('pointercancel', stop); removeEventListener('keydown', esc, true); if (!on) return;
    const t = e?.type === 'pointerup' ? over : null, where = cells, to = t && (typeof t._drop === 'function' ? t._drop() : t._drop); clear();
    const fly = () => { ghosts.forEach(([k]) => V.els.get(k)?.classList.remove('moving')); const a = layer.animate([{ transform: layer.style.transform }, { transform: 'none' }], { duration: D(180), easing: 'ease-out' }); const el = layer; a.onfinish = () => el.remove(); };
    if (!to) return fly();
    const files = keys.filter(k => typeof k !== 'string'), pinned = keys.length - files.length;
    if (to === dir && !where) return fly();
    if (to !== DESK && pinned && !files.length) { say('x', 'Este atalho fica na área de trabalho'); return fly(); }
    if (files.length && to !== dir && !files.some(f => !(f[2] && inside(f[2], to)))) { say('x', 'Uma pasta não cabe dentro dela mesma'); return fly(); }
    const D0 = spaces[area].deskView, b = D0.host.getBoundingClientRect(); if (where) ghosts.forEach(([k, , c]) => { const r = c.getBoundingClientRect(); D0.last.set(k, [r.left - b.left, r.top - b.top]); });
    layer.remove(); hold(() => { if (to !== dir) moveMany(dir, files, to); if (where) where.forEach((p, k) => setPos(k, p)); });
    if (where) { D0.pick(keys); D0.els.get(main)?.focus({ preventScroll: true }); } else V.pick([]);
  }
  const up = e => stop(e), esc = e => { if (on && e.key === 'Escape') { e.stopPropagation(); e.preventDefault(); stop(); } };
  addEventListener('pointermove', move); addEventListener('pointerup', up); addEventListener('pointercancel', stop); addEventListener('keydown', esc, true);
}
function rubber(zone, V) { // arrastar no vazio seleciona com um retângulo
  zone.addEventListener('pointerdown', ev => {
    if (ev.button || ev.target !== zone || overview) return; const x0 = ev.clientX, y0 = ev.clientY, keep = ev.ctrlKey ? [...V.sel] : []; let box; V.pick(keep);
    const move = e => { if (!box) { if (Math.hypot(e.clientX - x0, e.clientY - y0) < 5) return; box = h('div.band'); document.body.append(box); }
      const l = Math.min(x0, e.clientX), t = Math.min(y0, e.clientY), r = Math.max(x0, e.clientX), b = Math.max(y0, e.clientY); box.style.cssText = `left:${l}px;top:${t}px;width:${r - l}px;height:${b - t}px`;
      V.pick([...new Set([...keep, ...[...V.els].filter(([, el]) => { const q = el.getBoundingClientRect(); return q.left < r && q.right > l && q.top < b && q.bottom > t; }).map(([k]) => k)])]); };
    const up = () => { removeEventListener('pointermove', move); removeEventListener('pointerup', up); removeEventListener('pointercancel', up); box?.remove(); if (box && V.sel.size) V.els.get([...V.sel][0])?.focus({ preventScroll: true }); };
    addEventListener('pointermove', move); addEventListener('pointerup', up); addEventListener('pointercancel', up);
  });
}
function stepFocus(V, el, key) { // setas andam pelos ícones
  const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[key], a = el.getBoundingClientRect(); let best, bd = 1e9;
  V.els.forEach((x, k) => { if (x === el) return; const b = x.getBoundingClientRect(), u = b.left + b.width / 2 - a.left - a.width / 2, v = b.top - a.top, go = u * d[0] + v * d[1], off = Math.abs(u * d[1]) + Math.abs(v * d[0]); if (go > 8 && go + off * 3 < bd) { bd = go + off * 3; best = [k, x]; } });
  if (best) { V.pick([best[0]]); best[1].focus(); }
}
