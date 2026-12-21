// Janela de Configurações: menu com busca, páginas e o começo de tudo.
let setIdx; // [nome, página, palavras]; montado das próprias páginas, então nunca fica desatualizado
function setIndex() {
  if (setIdx) return setIdx; setIdx = []; const old = new Set(watchers);
  for (const [p, P] of Object.entries(PAGES)) { setIdx.push([p, p, P.k]); h('div', {}, ...P.f()).querySelectorAll('.ln > .grow > b, h3').forEach(b => { const n = b.textContent; if (n !== p && n !== 'Desinstalar' && !setIdx.some(x => x[0] === n && x[1] === p)) setIdx.push([n, p, b.nextSibling?.textContent || '']); }); }
  watchers.forEach(f => old.has(f) || watchers.delete(f)); return setIdx;
}
function findSet(raw) { const q = plain(raw.trim()), r = ([n, , k]) => { const a = plain(n); return a.startsWith(q) ? 0 : a.includes(q) ? 1 : q.length > 2 && plain(k).includes(q) ? 2 : 9; }; return q ? setIndex().map(x => [...x, r(x)]).filter(x => x[3] < 9).sort((a, b) => a[3] - b[3] || (b[0] === b[1]) - (a[0] === a[1])) : []; }
function settings(el, w, page = 'Aparência', item) {
  const inp = h('input', { placeholder: 'Buscar configuração', 'aria-label': 'Buscar configuração', oninput: () => nav(), onkeydown: e => { if (e.key === 'Enter') { const f = findSet(inp.value)[0]; if (f) w.go(f[1], f[0]); } if (e.key === 'Escape' && inp.value) { e.stopPropagation(); inp.value = ''; nav(); } } });
  const list = h('div.navl'), out = h('div.set');
  const nav = () => {
    const q = inp.value.trim(), top = list.scrollTop;
    if (q) { const L = findSet(q).slice(0, 14); list.replaceChildren(...(L.length ? L.map(([n, p]) => h('button.mi.two', { onclick: () => w.go(p, n) }, svg(PAGES[p].i, 18), h('span.grow', {}, h('b', {}, n), n !== p && h('small', {}, p)))) : [h('p.dim', { style: 'padding:16px 12px' }, `Nada encontrado para "${inp.value}".`)])); return; }
    list.replaceChildren(...GROUPS.flatMap(([g, L]) => [h('div.ng', {}, g), ...L.map(n => { const b = mi(n, PAGES[n].i, () => w.go(n), { pick: n === w.page }); if (n === w.page) b.lastChild.remove(); return b; })])); list.scrollTop = top;
  };
  w.go = (p, name) => {
    if (!PAGES[p]) p = 'Aparência'; const P = PAGES[p]; w.page = p; nav(); if (!inp.value) list.querySelector('.pick')?.scrollIntoView({ block: 'nearest' });
    const same = k => JSON.stringify(S[k]) === JSON.stringify(DEF[k]), re = P.r && btn('Voltar ao padrão', () => { P.r.forEach(k => S[k] = structuredClone(DEF[k])); apply(); w.go(p); }, '.sm');
    if (re) watch(re, () => re.hidden = P.r.every(same));
    out.replaceChildren(h('div.row', { style: 'min-height:34px;flex:none' }, h('h2.grow', {}, p), re), P.sim ? h('p.simn', {}, 'Página de exemplo: no teste, estes controles não mudam nada.') : '', ...P.f()); out.scrollTop = 0; apply();
    out.animate([{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }], { duration: D(180), easing: 'ease-out' });
    const hit = name && name !== p && [...out.querySelectorAll('.ln > .grow > b, h3, summary b')].find(b => b.textContent === name);
    if (hit) { const d = hit.closest('details'); if (d) d.open = true; const t = hit.closest('.ln, summary') || hit.parentNode; t.scrollIntoView({ block: 'center' }); t.classList.add('hit'); setTimeout(() => t.classList.remove('hit'), 1800); }
  };
  el.append(h('div.nav', {}, h('label.nf', {}, svg('search', 16), inp), list), out); w.title = 'Configurações'; w.go(page, item);
}
function openSet(p, n) { const w = W.find(w => w.app === 'set'); if (w) { w.go(p, n); focusW(w); } else openApp('set', { page: p, item: n }); }

let hotOn = false;
function start() {
  $('#track').append(...spaces); buildDesk(); buildTop(); apply(); started = true; goArea(0);
  spaces.forEach((s, i) => { s.addEventListener('contextmenu', e => { if (e.target === s) deskMenu(e); }); s.addEventListener('click', e => { if (overview && e.target === s) endOverview(); }); });
  addEventListener('keydown', e => {
    const k = e.key, top = mods[mods.length - 1];
    if (k === 'Escape') { if (at) endAlt(true); else if (top) top.esc && top.close(); else if (overview) endOverview(); else closePanel(); return; }
    if (at && k === 'Enter') { e.preventDefault(); return endAlt(); }
    if (top) return; if (k === 'F3' || (e.ctrlKey && e.code === 'Space')) { e.preventDefault(); if (!e.repeat) { endOverview(); quickSearch(); } return; }
    const f = { F2: () => { endOverview(); launcher(); }, F4: () => altTab(e.shiftKey ? -1 : 1), F6: showDesk, F8: startOverview, F9: () => { closePanel(true); endOverview(); capture(); } }[k];
    if (f && !e.altKey && !e.ctrlKey) { e.preventDefault(); f(); }
  });
  dockPeek();
  addEventListener('resize', () => { renderDock(); renderTop(); spaces.forEach(s => s.deskView.draw()); W.forEach(w => { if (w.max) place(w, zone(w.max)); else place(w, { left: Math.min(w.left, vw() - 80), top: Math.min(w.top, vh() - 80) }); }); if (overview) endOverview(); });
  let al = S.hide, dk = S.dock, ic = S.icon; watchers.add(() => { if (al !== S.hide || dk !== S.dock || ic !== S.icon) { al = S.hide; dk = S.dock; ic = S.icon; peek = false; dockAway(); spaces.forEach(s => s.deskView.draw()); W.forEach(w => w.max && geo(w, zone(w.max))); } });
  addEventListener('pointermove', e => { const c = S.hot && e.clientX < 2 && e.clientY < 2; if (c && !hotOn && !overview && !mods.length) startOverview(); hotOn = c; });
  setInterval(renderTop, 1000); matchMedia('(prefers-color-scheme: dark)').addEventListener('change', apply);
  setTimeout(() => openApp('hi'), D(250));
}
