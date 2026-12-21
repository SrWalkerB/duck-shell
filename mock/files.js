// Pastas e arquivos de mentira, guardados no navegador. A área de trabalho e a janela Arquivos usam a mesma vista.
const DESK = 'Área de trabalho', BIN = 'Lixeira', FKEY = 'shell-teste-arquivos';
let FSN = {}, TXT = {}, clip = null, held = 0; const views = new Set(); // item: [nome, ícone, pasta de destino, origem, id, lugar na grade]
FS[DESK] = [];
try { const o = JSON.parse(localStorage.getItem(FKEY) || 'null'); if (o && o.FS && o.FS[DESK]) { Object.assign(FS, o.FS); FSN = o.FSN || {}; TXT = o.TXT || {}; POS = o.POS || {}; } } catch {}
const newId = () => 'i' + Date.now().toString(36) + Math.random().toString(36).slice(2, 6), dirName = k => FSN[k] || k;
const deskKeys = () => ['Documentos', 'Downloads', BIN, ...FS[DESK]];
const hold = f => { held++; try { f(); } finally { held--; } fsChanged(); }; // várias mudanças, uma atualização
function fsChanged() { if (held) return; try { localStorage.setItem(FKEY, JSON.stringify({ FS, FSN, TXT, POS })); } catch {} views.forEach(v => v.host.isConnected ? v.draw() : v.seen && views.delete(v)); }
function freeName(dir, n) { const has = x => FS[dir].some(e => e[0].toLowerCase() === x.toLowerCase()); if (!has(n)) return n; const m = n.match(/^(.+?)(\.[^.]+)?$/); let i = 2; while (has(`${m[1]} ${i}${m[2] || ''}`)) i++; return `${m[1]} ${i}${m[2] || ''}`; }
const inside = (k, dir) => k === dir || (FS[k] || []).some(e => e[2] && inside(e[2], dir)); // pasta não entra nela mesma
function newItem(dir, folder) { const e = folder ? [freeName(dir, 'Nova pasta'), 'folder', newId()] : [freeName(dir, 'Novo arquivo.txt'), 'text-plain', null, null, newId()]; if (folder) { FS[e[2]] = []; FSN[e[2]] = e[0]; } FS[dir].push(e); fsChanged(); return e; }
function moveItem(from, e, to) {
  if (from === to || (e[2] && inside(e[2], to))) { if (from !== to) say('x', 'Uma pasta não cabe dentro dela mesma'); return; }
  FS[from] = FS[from].filter(x => x !== e); e[3] = to === BIN ? from : null; e[5] = null; e[0] = freeName(to, e[0]); if (e[2] && FSN[e[2]]) FSN[e[2]] = e[0]; FS[to].push(e); fsChanged();
}
const moveMany = (from, L, to) => hold(() => L.forEach(e => moveItem(from, e, to)));
function copyItem(e, to) { const c = [freeName(to, e[0]), e[1], null, null, newId()]; if (e[2]) { const kids = FS[e[2]].slice(); c[2] = newId(); FS[c[2]] = []; FSN[c[2]] = c[0]; kids.forEach(k => copyItem(k, c[2])); } else if (TXT[e[4]] !== undefined) TXT[c[4]] = TXT[e[4]]; FS[to].push(c); return c; }
function paste(to) {
  if (!clip) return; const L = clip.L.filter(e => FS[clip.dir]?.includes(e)); if (clip.cut) { moveMany(clip.dir, L, to); clip = null; fsChanged(); return; }
  hold(() => L.forEach(e => e[2] && inside(e[2], to) ? say('x', 'Uma pasta não cabe dentro dela mesma') : copyItem(e, to)));
}
const plural = L => L.length > 1 ? `${L.length} itens` : `"${L[0][0]}"`;
const wipe = e => { if (e[2] && FSN[e[2]]) { FS[e[2]].forEach(wipe); delete FS[e[2]]; delete FSN[e[2]]; } delete TXT[e[4]]; };
const restoreItem = e => moveItem(BIN, e, FS[e[3]] ? e[3] : DESK);
const emptyBin = () => FS[BIN].length ? ask('Esvaziar a lixeira?', 'Os arquivos somem de vez.', 'Esvaziar', () => { FS[BIN].forEach(wipe); FS[BIN] = []; fsChanged(); say('trash', 'Lixeira vazia'); }) : say('trash', 'A lixeira já está vazia');
const openItem = (e, w) => e[2] ? (w?.goDir ? w.goDir(e[2]) : openApp('files', { dir: e[2] })) : openApp('edit', { name: e[0], file: e });

function fileView(host, getDir, o = {}) { // o.fixed: atalhos que sempre aparecem; o.zone: usa a grade da área de trabalho; o.w: janela dona
  const V = { host, seen: false, draw, rename: null, dir: getDir, grid: !!o.zone, sel: new Set(), els: new Map(), last: new Map() }; views.add(V);
  const go = f => () => { closePanel(); f(); };
  V.pick = L => { V.sel = new Set(L); V.els.forEach((el, k) => el.classList.toggle('on', V.sel.has(k))); };
  V.keyOf = el => [...V.els].find(x => x[1] === el)?.[0];
  const picked = e => (V.sel.has(e) ? [...V.sel] : [e]).filter(k => typeof k !== 'string');
  function begin(e) { V.rename = e; draw(); }
  function itemMenu(ev, e) {
    ev.preventDefault(); ev.stopPropagation(); if (!V.sel.has(e)) V.pick([e]); const dir = getDir(), bin = dir === BIN, L = picked(e), one = L.length === 1;
    const del = go(() => ask(`Excluir ${plural(L)} de vez?`, 'Não dá para desfazer.', 'Excluir', () => { L.forEach(wipe); FS[BIN] = FS[BIN].filter(x => !L.includes(x)); fsChanged(); }));
    openPanel('item' + e[0], null, h('div.menu', { style: 'width:260px' }, !one && h("p.dim", { style: "padding:6px 12px 2px" }, `${L.length} itens`), bin ? [mi('Restaurar', 'reload', go(() => hold(() => L.forEach(restoreItem)))), h('span.sep'), mi('Excluir de vez', 'x', del, { bad: true })]
      : [one && [mi('Abrir', e[2] ? 'folder' : 'paste', go(() => openItem(e, o.w))), h('span.sep')], mi('Recortar', 'crop', go(() => { clip = { dir, L, cut: true }; draw(); })), mi('Copiar', 'copy', go(() => { clip = { dir, L }; draw(); })), one && e[2] && clip && mi('Colar dentro', 'paste', go(() => paste(e[2]))), one && mi('Renomear', 'pen', go(() => begin(e)), { key: 'F2' }), h('span.sep'), mi('Mover para a lixeira', 'trash', go(() => moveMany(dir, L, BIN)), { key: 'Del', bad: true })]), { x: ev.clientX, y: ev.clientY, label: one ? 'Opções de ' + e[0] : `Opções de ${L.length} itens` });
  }
  const tap = (el, k) => ({ // clique, Ctrl + clique, arrastar e setas valem para todo item
    onpointerdown: ev => { if (ev.button || overview) return; if (!ev.ctrlKey && !V.sel.has(k)) V.pick([k]); if (!ev.ctrlKey) startDrag(ev, V, k, [...V.sel]); },
    onclick: ev => { const s = new Set(V.sel); if (ev.ctrlKey) s.has(k) ? s.delete(k) : s.add(k); V.pick(ev.ctrlKey ? s : [k]); el().focus(); },
    onkeydown: ev => { if (ev.key.startsWith('Arrow')) { ev.preventDefault(); stepFocus(V, el(), ev.key); } else if (ev.key === 'Escape' && V.sel.size) V.pick([]); else if (ev.ctrlKey && 'acxv'.includes(ev.key.toLowerCase())) { ev.preventDefault(); const c = ev.key.toLowerCase(), L = picked(k); if (c === 'a') V.pick(V.els.keys()); else if (c === 'v') paste(getDir()); else if (L.length && getDir() !== BIN) { clip = { dir: getDir(), L, cut: c === 'x' }; draw(); } } } });
  function field(e) {
    let end = false; const i = h('input.ren', { value: e[0], 'aria-label': 'Nome', spellcheck: 'false', onkeydown: ev => { ev.stopPropagation(); if (ev.key === 'Enter') ok(); if (ev.key === 'Escape') { end = true; V.rename = null; draw(); } }, onblur: () => ok(true), onclick: ev => ev.stopPropagation(), ondblclick: ev => ev.stopPropagation(), onpointerdown: ev => ev.stopPropagation() });
    const ok = soft => {
      if (end) return; const n = i.value.trim(), why = !n ? 'Escreva um nome' : /[/]/.test(n) ? 'O nome não pode ter /' : FS[getDir()].some(x => x !== e && x[0].toLowerCase() === n.toLowerCase()) ? 'Já existe um item com esse nome aqui' : '';
      if (why && !soft) { say('x', why); return i.animate([0, -7, 6, -4, 0].map(x => ({ transform: `translateX(${x}px)` })), D(260)); }
      end = true; V.rename = null; if (!why) { e[0] = n; if (e[2] && FSN[e[2]]) FSN[e[2]] = n; } fsChanged(); };
    setTimeout(() => { i.focus({ preventScroll: true }); const p = e[2] ? -1 : e[0].lastIndexOf('.'); i.setSelectionRange(0, p > 0 ? p : e[0].length); }); return i;
  }
  const card = e => {
    const dir = getDir(), ren = V.rename === e; let el; const t = tap(() => el, e);
    el = h(ren ? 'div.fi' : 'button.fi' + (clip?.cut && clip.L.includes(e) ? '.cutd' : ''), ren ? {} : { title: 'Clique duas vezes para abrir', ...t, ondblclick: () => { if (!overview) dir === BIN ? say('trash', 'Restaure o item para abrir') : openItem(e, o.w); }, oncontextmenu: ev => itemMenu(ev, e),
      onkeydown: ev => { const k = ev.key; if (k === 'Enter' && dir !== BIN) { ev.preventDefault(); openItem(e, o.w); } else if (k === 'F2' && dir !== BIN) { ev.preventDefault(); ev.stopPropagation(); begin(e); } else if (k === 'Delete' && dir !== BIN) moveMany(dir, picked(e), BIN); else t.onkeydown(ev); } }, img(e[1]), ren ? field(e) : h('span', {}, e[0]));
    if (e[2] && !ren) el._drop = e[2]; return el;
  };
  const fixed = ([ic, n]) => { let el; const t = tap(() => el, n); el = h('button.fi', { title: 'Clique duas vezes para abrir', ...t, ondblclick: () => overview || openApp('files', { dir: n }), onkeydown: ev => { if (ev.key === 'Enter') openApp('files', { dir: n }); else t.onkeydown(ev); }, oncontextmenu: ev => { ev.preventDefault(); ev.stopPropagation(); V.pick([n]); openPanel('fix' + n, null, h('div.menu', { style: 'width:240px' }, mi('Abrir', 'folder', go(() => openApp('files', { dir: n }))), n === BIN && mi('Esvaziar a lixeira', 'trash', go(emptyBin), { bad: true })), { x: ev.clientX, y: ev.clientY, label: n }); } }, img(ic), h('span', {}, n)); el._drop = n; return el; };
  function draw() {
    V.seen ||= host.isConnected; const L = FS[getDir()] || [], had = V.keyOf(document.activeElement), F = o.fixed || [];
    V.els = new Map([...F.map(f => [f[1], fixed(f)]), ...L.map(e => [e, card(e)])]); let kids = [...V.els.values()];
    if (V.grid) {
      const at = gridLayout([...V.els.keys()]), last = new Map(), rest = kids.length - at.size;
      V.els.forEach((el, k) => { const p = at.get(k); if (!p) return V.els.delete(k); const x = p[0] * CELL.w, y = p[1] * CELL.h, b = V.last.get(k); last.set(k, [x, y]); el.style.left = x + 'px'; el.style.top = y + 'px'; if (b && (b[0] !== x || b[1] !== y)) el.animate([{ transform: `translate(${b[0] - x}px,${b[1] - y}px)` }, { transform: 'none' }], { duration: D(200), easing: 'cubic-bezier(.2,.8,.2,1)' }); });
      V.last = last; kids = [...V.els.values()]; if (rest > 0) { const g = gridSize(); kids.push(h('button.fi.more', { style: `left:${(g.c - 1) * CELL.w}px;top:${(g.r - 1) * CELL.h}px`, onclick: () => openApp('files', { dir: DESK }) }, img('folder'), h('span', {}, `Mais ${rest}`))); }
    }
    host.replaceChildren(...kids, ...(!L.length && !o.fixed ? [h('p.dim', {}, getDir() === BIN ? 'A lixeira está vazia.' : 'Pasta vazia. Clique com o botão direito para criar algo aqui.')] : []));
    V.pick([...V.sel].filter(k => V.els.has(k))); if (had && !V.rename) V.els.get(had)?.focus({ preventScroll: true });
  }
  V.create = (folder, x, y) => { let e; hold(() => { e = newItem(getDir(), folder); if (V.grid && x !== undefined) { const b = host.getBoundingClientRect(); e[5] = dropCells([e], e, [Math.floor((x - b.left) / CELL.w), Math.floor((y - b.top) / CELL.h)]).get(e) || null; } }); V.pick([e]); begin(e); return e; };
  V.menu = (ev, extra = []) => { ev.preventDefault(); const bin = getDir() === BIN; openPanel('desk', null, h('div.menu', { style: 'width:280px' }, bin ? mi('Esvaziar a lixeira', 'trash', go(emptyBin), { bad: true }) : [mi('Nova pasta', 'folder', go(() => V.create(true, ev.clientX, ev.clientY))), mi('Novo arquivo de texto', 'paste', go(() => V.create(false, ev.clientX, ev.clientY))), clip && mi('Colar', 'copy', go(() => paste(getDir()))), mi('Abrir terminal aqui', 'window', go(() => launch('term')))], extra), { x: ev.clientX, y: ev.clientY, label: dirName(getDir()) }); };
  const zone = o.zone || host; zone._drop = getDir; rubber(zone, V); draw(); return V;
}
function filesApp(el, w, o) {
  const hist = []; let cur = FS[o.dir] ? o.dir : 'Início'; const grid = h('div.files'), nav = h('div.nav', { style: 'width:206px' }), ti = h('b.grow.cut'), tools = h('div.row', { style: 'gap:4px' });
  const go = (d, back) => { if (!FS[d]) d = 'Início'; if (!back) hist.push(cur); cur = d; show(); }; w.goDir = go;
  const V = fileView(grid, () => FS[cur] ? cur : 'Início', { w });
  const show = () => {
    w.setTitle(dirName(cur)); ti.textContent = dirName(cur);
    nav.replaceChildren(...[['Início', 'home'], [DESK, 'screen'], ['Documentos', 'folder'], ['Downloads', 'folder'], ['Imagens', 'image'], ['Projetos', 'folder'], [BIN, 'trash']].map(([n, i]) => { const b = mi(n, i, () => go(n), { pick: n === cur }); if (n === cur) b.lastChild.remove(); return b; }));
    tools.replaceChildren(...(cur === BIN ? [btn('Esvaziar', emptyBin, '.sm')] : [btn('Novo arquivo', () => V.create(false), '.sm'), btn('Nova pasta', () => V.create(true), '.sm')]));
    V.rename = null; V.sel.clear(); V.draw(); grid.animate([{ opacity: 0 }, { opacity: 1 }], D(140));
  };
  grid.addEventListener('contextmenu', ev => { if (ev.target === grid || ev.target.tagName === 'P') V.menu(ev); else if (ev.target.closest('input')) ev.stopPropagation(); });
  el.append(nav, h('div.col.grow', {}, h('div.tool', {}, rb('Voltar', 'back', () => hist.length && go(hist.pop(), true), '.s.t'), ti, tools), grid)); show();
}
function editApp(el, w, o) {
  const f = o.file, text = f && /\.(txt|md|qml)$/i.test(f[0]) || f?.[4], name = () => f ? f[0] : o.name || 'Sem título'; w.title = name();
  const ta = h('textarea', { 'aria-label': 'Texto', placeholder: 'Escreva alguma coisa…', oninput: () => { if (!w.dirty) { w.dirty = true; w.setTitle('• ' + name()); if (b) b.disabled = false; } }, onkeydown: e => { if (e.ctrlKey && e.key.toLowerCase() === 's') { e.preventDefault(); save(); } } }), b = text && btn('Salvar', () => save(), '.sm.p');
  ta.value = f && TXT[f[4]] !== undefined ? TXT[f[4]] : f && f[4] ? '' : o.name ? 'Conteúdo de exemplo de ' + o.name + '.' : '';
  const save = () => { if (!text) return; f[4] ||= newId(); TXT[f[4]] = ta.value; w.dirty = false; b.disabled = true; w.setTitle(name()); fsChanged(); say('check', 'Salvo'); };
  if (b) b.disabled = true; el.append(h('div.col.grow', {}, b && h('div.tool', {}, h('span.dim.grow', {}, 'Ctrl + S salva'), b), ta)); if (f) setTimeout(() => ta.focus({ preventScroll: true }));
}
function buildDesk() { spaces.forEach(s => { const box = h('div.desk'), V = fileView(box, () => DESK, { zone: s, fixed: [['folder-documents', 'Documentos'], ['folder-download', 'Downloads'], ['user-trash', BIN]] }); s.prepend(box); s.deskView = V; }); }
