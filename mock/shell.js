// Base do protótipo: estado, janelas, dock, áreas e painéis.
const $ = s => document.querySelector(s);
const svg = (n, s = 18, w = 1.6) => { const t = document.createElement('span'); t.style.display = 'contents'; t.innerHTML = `<svg aria-hidden="true" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${n === 'more' ? 3 : w}" stroke-linecap="round" stroke-linejoin="round" style="flex:none;display:block"><path d="${ICONS[n]}"/></svg>`; return t.firstChild; };
function h(sel, props, ...kids) {
  const [tag, ...cls] = sel.split('.'), el = document.createElement(tag || 'div');
  if (cls.length) el.className = cls.join(' ');
  if (tag === 'button') el.type = 'button';
  for (const [k, v] of Object.entries(props || {})) {
    if (v === undefined || v === null || v === false) continue;
    if (k === 'style') el.style.cssText = v; else if (k === 'text') el.textContent = v;
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v); else el.setAttribute(k, v === true ? '' : v);
  }
  el.append(...kids.flat(9).filter(x => x !== null && x !== undefined && x !== false));
  return el;
}
const img = (n, s) => h('img', { src: `img/${n}.png`, alt: '', draggable: 'false', style: s ? `width:${s}px;height:${s}px;flex:none` : '' });

/* ---------- estado ---------- */
const DEF = { theme: 'light', accent: '#a3213f', wall: 'bgD', alpha: 74, blur: true, dock: 'icons', icon: 52, hide: 'never', clockAt: 'center', group: true, only: false, trash: true, lift: true, anim: !matchMedia('(prefers-reduced-motion: reduce)').matches, speed: 100, min: 'dock', open: 'grow', wifi: true, net: 'Casa', bt: true, dnd: false, night: false, vol: 64, bright: 100, mic: 72, out: 'Fone Bluetooth', kb: 'US', toast: 5, auto: { dc: true, steam: false, sp: false }, av: { sp: 80, web: 45 },
  // barra, relógio e áreas
  h24: true, secs: false, showDate: true, showWd: true, week: 0, showAreas: true, areas: 4, loop: false, showTray: true, showBg: true, showKb: true, hot: false, tabAll: true, tabMin: true,
  // janelas, texto e avisos
  wbSide: 'right', wbLook: 'icons', dbl: 'max', snap: true, newWin: 'cascade', focus: 'click', radius: 14, text: 100, font: 'Inter', contrast: false, tpos: 'tr', mute: {}, temp: 50,
  kbs: ['US', 'BR'], keys: {}, custom: [], air: false,
  preview: true, showDesk: true, deskIcons: true, gone: [], pins: ['files', 'web', 'mail', 'tg', 'sp', 'code', 'term', 'gimp', 'steam', 'cal', 'set'], order: [],
  // só aparecem no teste, não mudam nada
  sim: {}, welcomed: false, v: 2 };
const S = structuredClone(DEF);
try { const o = JSON.parse(localStorage.getItem('shell-teste') || '{}'); if ((o.v || 1) < 2) { delete o.wbSide; delete o.wbLook; o.v = 2; } if (o.always === false && !o.hide) o.hide = 'max'; delete o.always; Object.assign(S, o); } catch {} // v2: botões da janela à direita, em ícones
const FONTS = { Inter: 'Inter, system-ui, sans-serif', Sistema: 'system-ui, sans-serif', Serifa: 'Georgia, "Noto Serif", serif', Mono: '"JetBrains Mono", ui-monospace, monospace' };
const D = ms => S.anim ? ms * 100 / S.speed : 1;
const watchers = new Set();
function set(k, v) { S[k] = v; apply(); }
function apply() {
  syncGone();
  const r = document.documentElement, dark = S.theme === 'dark' || (S.theme === 'auto' && matchMedia('(prefers-color-scheme: dark)').matches);
  r.dataset.theme = dark ? 'dark' : 'light';
  document.body.className = document.body.className.replace(/\b(wbr|wbi)\b/g, '').trim(); document.body.classList.toggle('nodesk', !S.deskIcons); document.body.classList.toggle('wbr', S.wbSide === 'right'); document.body.classList.toggle('wbi', S.wbLook === 'icons'); r.toggleAttribute('data-contrast', S.contrast); $('#toasts').className = S.tpos;
  const v = { '--rad': S.radius + 'px', '--txt': S.text / 100, '--font': FONTS[S.font] || FONTS.Inter, '--k': S.anim ? 100 / S.speed : .001, '--ac': S.accent, '--ga': S.contrast ? 1 : S.alpha / 100, '--gs': S.contrast ? 1 : S.alpha / 100, '--blur': S.blur ? '30px' : '0px' };
  for (const k in v) r.style.setProperty(k, v[k]);
  const w = $('#wall'), url = `url("img/${S.wall}.jpg")`;
  if (w.dataset.w !== S.wall) {
    if (w.dataset.w && S.anim) { const o = h('div.wallOld', { style: `background-image:url("img/${w.dataset.w}.jpg")` }); w.after(o); o.animate([{ opacity: 1 }, { opacity: 0 }], D(500)).onfinish = () => o.remove(); }
    w.style.backgroundImage = url; w.dataset.w = S.wall;
  }
  $('#night').style.opacity = S.night ? .12 + S.temp / 100 * .32 : 0; $('#bright').style.opacity = (100 - S.bright) / 100 * .75;
  try { localStorage.setItem('shell-teste', JSON.stringify(S)); } catch {}
  W.forEach(w => { if (w.area >= S.areas) { w.area = S.areas - 1; spaces[w.area].append(w.el); } }); if (area >= S.areas) goArea(S.areas - 1);
  renderDock(); renderTop(); watchers.forEach(f => f());
}
const watch = (el, f) => { const g = () => { if (el.isConnected) f(); else if (el._seen) watchers.delete(g); el._seen ||= el.isConnected; }; f(); watchers.add(g); return el; };

/* ---------- controles ---------- */
const toggle = (label, get, setv) => { const b = h('button.sw', { role: 'switch', 'aria-label': label, onclick: () => setv(!get()) }); return watch(b, () => b.setAttribute('aria-checked', !!get())); };
const tg = (k, l) => toggle(l, () => S[k], v => set(k, v));
function range(label, get, setv, o = {}) {
  const { min = 0, max = 100, step = 1, fmt = v => v + '%', icon } = o;
  const i = h('input', { type: 'range', min, max, step, 'aria-label': label, oninput: () => { setv(+i.value); up(); } }), p = h('span.pct');
  const up = () => { const v = get(); if (+i.value !== v) i.value = v; i.style.setProperty('--v', (v - min) / (max - min) * 100 + '%'); p.textContent = fmt(v); };
  return watch(h('div.row.grow', {}, icon && svg(icon, 20), i, p), up);
}
const seg = (k, opts, label) => { const r = h('div.seg', { role: 'group', 'aria-label': label }); opts.forEach(([v, n]) => r.append(h('button', { 'data-v': v, onclick: () => set(k, v) }, n))); return watch(r, () => [...r.children].forEach(b => b.setAttribute('aria-pressed', b.dataset.v === String(S[k])))); };
const rb = (label, ic, fn, cls = '') => h('button.rb' + cls, { 'aria-label': label, title: label, onclick: fn }, svg(ic, 18));
const btn = (t, fn, cls = '') => h('button.btn' + cls, { onclick: fn }, t);
const mi = (t, ic, fn, o = {}) => h('button.mi' + (o.bad ? '.bad' : '') + (o.pick ? '.pick' : ''), { onclick: fn }, o.img ? img(o.img, 20) : ic && svg(ic, 18), h('span.grow.cut', {}, t), o.key && h('span.dim', {}, o.key), o.pick && svg('check', 18, 2.2));
const av = (n, l = 'U', c) => h('span.av', { 'aria-hidden': 'true', style: `width:${n}px;height:${n}px;font-size:${n * .4}px;${c ? 'background:' + c : ''}` }, l);

/* ---------- janelas e áreas ---------- */
const W = []; let Z = 10, area = 0, uid = 0, overview = false;
const TOP = 46, vw = () => innerWidth, vh = () => innerHeight;
const botH = () => S.hide === 'never' ? $('#dock').offsetHeight + 24 : 0;
const spaces = [0, 1, 2, 3].map(n => h('section.ws', { 'aria-label': `Área de trabalho ${n + 1}`, style: `left:${n * 100}vw` }));
const wins = (a = area) => W.filter(w => w.area === a);
const act = () => wins().filter(w => !w.min).sort((a, b) => b.z - a.z)[0];
const place = (w, g) => { for (const k in g) w.el.style[k] = g[k] + 'px'; Object.assign(w, g); };

function openApp(id, o = {}) {
  if (gone(id)) return say('x', `${APPS[id].n} não está instalado`);
  const A = APPS[id], n = W.length, wd = Math.min(A.w || 860, vw() - 40), hd = Math.min(A.h || 560, vh() - TOP - botH() - 16);
  const w = { id: ++uid, app: id, area: o.area ?? area, min: false, max: null, title: A.title || A.n, z: ++Z };
  const maxL = Math.max(10, vw() - wd - 20), maxT = Math.max(TOP + 6, vh() - botH() - hd - 10);
  const L = Math.min(maxL, (A.small ? vw() * .36 : (vw() - wd) / 2 - 90) + (n % 7) * 38), T = Math.min(maxT, TOP + 26 + (n % 7) * 30);
  const wb = (l, ic, f) => h('button', { 'aria-label': l, title: l, onclick: f }, h('span', {}, svg(ic, 11, 3)));
  w.tt = h('b.cut'); w.body = h('div.body');
  w.el = h('section.win', { 'aria-label': w.title, tabindex: '-1' },
    h('div.tb', { onpointerdown: e => drag(w, e), ondblclick: e => { if (e.target.closest('.wb')) return; if (S.dbl === 'max') maxi(w); if (S.dbl === 'min') mini(w); } }, h('div.wb', {}, wb('Fechar', 'x', () => closeW(w)), wb('Minimizar', 'min', () => mini(w)), wb('Maximizar', 'max', () => maxi(w))), w.tt, h('span', { style: 'width:70px' })),
    w.body, ...['r', 'b', 'c'].map(d => h('div.rz.' + d, { onpointerdown: e => resize(w, e, d) })));
  if (A.dark) w.el.classList.add('dark');
  w.el.addEventListener('pointerdown', () => { if (!overview) focusW(w); }, true);
  w.el.addEventListener('click', e => { if (overview) { e.stopPropagation(); endOverview(w); } }, true);
  w.el.addEventListener('pointerenter', () => { if (S.focus === 'hover' && !overview && !panel && act() !== w) focusW(w); });
  w.setTitle = t => { w.title = t; w.tt.textContent = t; w.el.setAttribute('aria-label', t); renderDock(); };
  place(w, S.newWin === 'center' ? { left: (vw() - wd) / 2, top: Math.max(TOP + 4, TOP + (vh() - TOP - botH() - hd) / 2), width: wd, height: hd } : { left: Math.max(10, L), top: Math.max(TOP + 4, T), width: wd, height: hd });
  W.push(w); spaces[w.area].append(w.el);
  A.render(w.body, w, o); w.setTitle(w.title);
  if (w.area === area) focusW(w);
  const K = { grow: [{ transform: 'scale(.86)', opacity: 0 }, { transform: 'none', opacity: 1 }], rise: [{ transform: 'translateY(60px)', opacity: 0 }, { transform: 'none', opacity: 1 }], fade: [{ opacity: 0 }, { opacity: 1 }] }[S.open];
  w.el.style.transformOrigin = '50% 50%';
  w.el.animate(K, { duration: D(220), easing: 'cubic-bezier(.2,.8,.2,1)' }).onfinish = () => w.el.style.transformOrigin = '';
  return w;
}
function launch(id) { // ícone pulsa até a janela chegar
  closePanel(); if (overview) endOverview();
  const i = dockItem(id)?.querySelector('img');
  if (i && S.anim) i.animate([{ transform: 'none' }, { transform: 'translateY(-16px)' }, { transform: 'none' }], { duration: D(320), easing: 'ease-in-out' });
  setTimeout(() => { bg = bg.filter(b => b.id !== id); openApp(id); renderTop(); }, S.anim ? Math.min(D(260), 600) : 0);
}
function focusW(w) {
  if (!w) { mark(); return; }
  if (w.area !== area) goArea(w.area, true);
  if (w.min) return restore(w);
  w.z = w.el.style.zIndex = ++Z; mark();
}
function mark() { const a = act(); W.forEach(w => w.el.classList.toggle('on', w === a)); renderDock(); }
function toDock(w) { // distância da janela até o ícone dela na dock
  const r = (dockItem(w.app, w.id) || $('#dock')).getBoundingClientRect(), s = Math.max(.05, Math.min(.14, r.width / w.width));
  return `translate(${r.left + r.width / 2 - w.left - w.width * s / 2}px, ${r.top + r.height / 2 - w.top - w.height * s / 2}px) scale(${s})`;
}
function mini(w) {
  w.min = true; w.anim?.cancel(); mark();
  const K = S.min === 'dock' ? [{ transform: 'none', opacity: 1 }, { opacity: .9, offset: .6 }, { transform: toDock(w), opacity: 0 }] : [{ transform: 'none', opacity: 1 }, { transform: 'scale(.92)', opacity: 0 }];
  w.anim = w.el.animate(K, { duration: D(S.min === 'dock' ? 280 : 140), easing: 'cubic-bezier(.4,0,.6,1)', fill: 'forwards' });
  w.anim.onfinish = () => { if (w.min) w.el.hidden = true; w.anim.cancel(); };
}
function restore(w) {
  w.anim?.cancel(); w.min = false; w.el.hidden = false; w.z = w.el.style.zIndex = ++Z; mark();
  const K = S.min === 'dock' ? [{ transform: toDock(w), opacity: 0 }, { opacity: 1, offset: .35 }, { transform: 'none', opacity: 1 }] : [{ transform: 'scale(.92)', opacity: 0 }, { transform: 'none', opacity: 1 }];
  w.anim = w.el.animate(K, { duration: D(S.min === 'dock' ? 260 : 160), easing: 'cubic-bezier(.2,.8,.2,1)' });
}
function closeW(w) {
  if (!W.includes(w)) return;
  W.splice(W.indexOf(w), 1); w.el.inert = true; mark(); APPS[w.app].onclose?.(w);
  w.el.style.transformOrigin = '50% 50%';
  w.el.animate([{ transform: 'none', opacity: 1 }, { transform: 'scale(.9)', opacity: 0 }], { duration: D(140), easing: 'ease-in', fill: 'forwards' }).onfinish = () => w.el.remove();
}
const zone = m => { const H = vh() - TOP - botH(), x = Math.round(vw() / 2); return { full: { left: 0, top: TOP, width: vw(), height: H }, left: { left: 0, top: TOP, width: x, height: H }, right: { left: x, top: TOP, width: vw() - x, height: H } }[m]; };
function geo(w, g) { w.el.classList.add('geo'); void w.el.offsetWidth; place(w, g); clearTimeout(w.gt); w.gt = setTimeout(() => w.el.classList.remove('geo'), D(220) + 30); }
function maxi(w, m = 'full') {
  focusW(w);
  if (w.max === m) { geo(w, w.old); w.max = null; } else { if (!w.max) w.old = { left: w.left, top: w.top, width: w.width, height: w.height }; w.max = m; geo(w, zone(m)); }
  w.el.classList.toggle('full', !!w.max); dockAway();
}
function drag(w, e) {
  if (e.button || e.target.closest('.wb')) return;
  const el = e.currentTarget; el.setPointerCapture(e.pointerId);
  let sx = e.clientX, sy = e.clientY, ox = w.left, oy = w.top, moved = false, z = null; const sn = $('#snap');
  const mv = e => {
    if (!moved && Math.hypot(e.clientX - sx, e.clientY - sy) < 5) return;
    if (!moved) { moved = true; if (w.max) { const f = (sx - w.left) / w.width; ox = sx - w.old.width * f; w.el.classList.remove('full', 'geo'); place(w, { ...w.old, left: ox, top: oy }); w.max = null; dockAway(); } }
    place(w, { left: ox + e.clientX - sx, top: Math.max(TOP, Math.min(vh() - 50, oy + e.clientY - sy)) });
    const n = !S.snap ? null : e.clientX < 8 ? 'left' : e.clientX > vw() - 8 ? 'right' : e.clientY < TOP ? 'full' : null;
    if (n !== z) { z = n; if (z) { const g = zone(z); if (sn.hidden) { Object.assign(sn.style, { left: e.clientX - 60 + 'px', top: e.clientY - 40 + 'px', width: '120px', height: '80px' }); sn.hidden = false; void sn.offsetWidth; } Object.assign(sn.style, { left: g.left + 8 + 'px', top: g.top + 8 + 'px', width: g.width - 16 + 'px', height: g.height - 16 + 'px' }); } else sn.hidden = true; }
  };
  const up = () => { el.removeEventListener('pointermove', mv); el.removeEventListener('pointerup', up); el.removeEventListener('pointercancel', up); sn.hidden = true; if (z) { w.old = { left: ox, top: Math.max(TOP + 10, oy), width: w.width, height: w.height }; w.max = null; w.max = z; geo(w, zone(z)); w.el.classList.add('full'); dockAway(); } };
  el.addEventListener('pointermove', mv); el.addEventListener('pointerup', up); el.addEventListener('pointercancel', up);
}
function resize(w, e, d) {
  const el = e.currentTarget; el.setPointerCapture(e.pointerId); e.preventDefault();
  const sx = e.clientX, sy = e.clientY, a = w.width, b = w.height; w.max = null; w.el.classList.remove('full');
  const mv = e => place(w, { width: d === 'b' ? a : Math.max(320, a + e.clientX - sx), height: d === 'r' ? b : Math.max(220, b + e.clientY - sy) });
  el.addEventListener('pointermove', mv); el.addEventListener('pointerup', () => el.removeEventListener('pointermove', mv), { once: true });
}
function goArea(n, keep) {
  if (S.loop) n = (n + S.areas) % S.areas; if (n < 0 || n >= S.areas) return; area = n;
  $('#track').style.transform = `translateX(${-n * 100}vw)`; spaces.forEach((s, i) => s.inert = i !== n);
  if (!keep) mark(); else renderDock(); renderTop(); dockAway();
}

/* ---------- dock ---------- */
const items = new Map();
const dockItem = (app, id) => items.get('w' + id) || items.get(app) || [...items.values()].find(x => x.dataset.app === app);
const seen = app => W.filter(w => w.app === app && (!S.only || w.area === area));
function renderDock() {
  const k = $('#dock'), names = S.dock === 'names'; let list = [];
  const apps = [...new Set([...(names ? [] : S.pins), ...W.map(w => w.app)])];
  for (const a of apps) { const ws = seen(a); if (ws.length && !S.group) ws.forEach(w => list.push(['w' + w.id, a, [w]])); else if (ws.length || (!names && S.pins.includes(a))) list.push([a, a, ws]); }
  list = sortDock(list);
  k.className = 'glass ' + (names ? 'names' + (S.group ? '' : ' solo') : S.lift ? 'lift' : '') + (k.classList.contains('away') ? ' away' : '') + (dockDrag ? ' sorting' : '');
  const fit = (vw() - 90) / Math.max(1, list.length + 1) - 16; k.style.setProperty('--icon', Math.max(24, Math.min(S.icon, fit)) + 'px');
  let head = k.querySelector('.launch'); if (names && !head) k.prepend(h('button.launch', { 'aria-label': 'Aplicativos', onclick: e => launcher(e.currentTarget) }, svg('grid', 24)), h('span.bar')); if (!names && head) { head.nextSibling.remove(); head.remove(); }
  const keep = new Set(list.map(l => l[0]));
  for (const [key, el] of items) if (!keep.has(key)) { items.delete(key); el.remove(); }
  const a = act(); let ref = k.querySelector('.launch')?.nextSibling || null;
  for (const [key, app, ws] of list) {
    let el = items.get(key);
    if (!el) { el = h('button.di', { 'data-app': app, onclick: () => { if (el._dragged) el._dragged = false; else dockClick(el); }, onpointerdown: e => dockDown(e, el), onkeydown: e => dockKey(e, el), oncontextmenu: e => { e.preventDefault(); e.stopPropagation(); dockMenu(el); }, onpointerenter: e => { if (e.pointerType !== 'touch') dockHover(el); }, onpointerleave: () => dockHover() }); items.set(key, el); if (k.isConnected && started) el.animate([{ transform: 'scale(.3)', opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: D(200), easing: 'cubic-bezier(.3,1.5,.5,1)' }); }
    el.ws = ws; const on = ws.includes(a), last = [...ws].sort((x, y) => y.z - x.z)[0], label = ws.length ? `${APPS[app].n}, ${ws.length} janela${ws.length > 1 ? 's' : ''}` : APPS[app].n;
    el.setAttribute('aria-label', label); const sig = [names, on, ws.length, last?.title, ws.every(w => w.min)].join('|');
    if (el.sig !== sig) {
      el.sig = sig; el.classList.toggle('on', on); el.classList.toggle('min', ws.length > 0 && ws.every(w => w.min));
      let im = el.querySelector('img'); if (!im) el.append(im = img(APPS[app].icon));
      while (im.nextSibling) im.nextSibling.remove();
      if (names) el.append(h('span.cut.grow', {}, last?.title || APPS[app].n), ws.length > 1 ? h('span.n', {}, ws.length) : ''); else if (ws.length) el.append(h('span.dots', {}, ws.slice(0, 5).map((_, i) => h('i' + (on && !i ? '.on' : '')))));
    }
    const want = ref ? ref.nextSibling : k.firstChild; if (want !== el) k.insertBefore(el, want); ref = el;
  }
  let t = k.querySelector('.trash'); if (S.trash && !names) { if (!t) { t = h('button.di.trash', { 'aria-label': 'Lixeira', onclick: () => openApp('files', { dir: BIN }), onpointerenter: () => { dockHover(t); }, onpointerleave: () => dockHover() }, img('user-trash')); t._drop = BIN; k.append(h('span.bar'), t); } } else if (t) { t.previousSibling.remove(); t.remove(); }
  let sd = k.querySelector('.showD'); if (S.showDesk && !sd) sd = h('button.showD', { 'aria-label': 'Mostrar a área de trabalho', onclick: showDesk, onpointerenter: () => dockHover(sd), onpointerleave: () => dockHover() }, svg('desk', 20)); if (!S.showDesk) sd?.remove(); else { if (k.lastChild !== sd) k.append(sd); const back = hidden_().length > 0; sd.classList.toggle('on', back); sd.setAttribute('aria-label', back ? 'Voltar as janelas' : 'Mostrar a área de trabalho'); }
}
function tip(el) { const t = $('#tip'); const c = el?.querySelector('.cut'); if (!el || panel || (c && c.scrollWidth <= c.clientWidth)) { t.hidden = true; return; } const r = el.getBoundingClientRect(); t.textContent = c ? c.textContent : el.getAttribute('aria-label').split(',')[0]; t.style.left = r.left + r.width / 2 + 'px'; t.style.top = r.top - 46 + 'px'; t.hidden = false; t.animate([{ opacity: 0, translate: '0 6px' }, { opacity: 1, translate: '0 0' }], D(120)); }
let deskHid = []; // janelas que o botão escondeu; só voltam se nada foi aberto depois
const hidden_ = () => wins().some(w => !w.min) ? [] : deskHid.filter(w => W.includes(w) && w.min && w.area === area);
function showDesk() {
  closePanel(true); tip(); if (overview) endOverview(); const back = hidden_();
  if (back.length) { deskHid = []; back.sort((a, b) => a.z - b.z).forEach(restore); } else { const L = wins().filter(w => !w.min); deskHid = [...deskHid.filter(w => w.area !== area), ...L]; L.forEach(mini); } dockAway();
}
function dockClick(el) {
  const ws = el.ws; tip(); if (!ws.length) return launch(el.dataset.app);
  if (ws.length > 1) return S.preview ? openPv(el, true) : winList(el); closePv();
  const w = ws[0]; w === act() ? mini(w) : focusW(w);
}
function dockAway() { const k = $('#dock'); k.classList.toggle('away', !peek && (S.hide === 'auto' || (S.hide === 'max' && wins().some(w => w.max && !w.min)))); }
let peek = false, started = false;

/* ---------- painéis ---------- */
let panel = null;
function closePanel(quick) { closePv(); if (!panel) return; const p = panel; panel = null; p.a?.setAttribute('aria-expanded', 'false'); p.el.inert = true; p.el.animate([{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'scale(.97)' }], { duration: quick ? 1 : D(120), easing: 'ease-in', fill: 'forwards' }).onfinish = () => p.el.remove(); }
function openPanel(key, anchor, el, o = {}) { // cresce a partir do botão que abriu
  const same = panel?.key === key; closePanel(); tip(); if (same) return null;
  el.classList.add('glass', 'panel'); el.setAttribute('role', 'dialog'); el.setAttribute('aria-label', o.label || key); $('#layer').append(el);
  if (o.center) { el.style.left = (vw() - el.offsetWidth) / 2 + 'px'; el.style.top = vh() * .2 + 'px'; el.animate([{ opacity: 0, transform: 'scale(.95) translateY(-8px)' }, { opacity: 1, transform: 'none' }], { duration: D(140), easing: 'cubic-bezier(.2,.9,.2,1)' }); panel = { key, el, a: anchor }; return el; }
  const r = anchor?.getBoundingClientRect?.() || { left: o.x, right: o.x, top: o.y, bottom: o.y, width: 0 }, w = el.offsetWidth, H = el.offsetHeight;
  const up = r.top > vh() / 2; let L = o.x !== undefined ? o.x : o.align === 'right' ? vw() - 20 - w : o.align === 'left' ? r.left : r.left + r.width / 2 - w / 2;
  L = Math.max(12, Math.min(vw() - w - 12, L)); let T = o.x !== undefined ? Math.min(o.y, vh() - H - 12) : up ? null : 50;
  el.style.left = L + 'px'; if (T === null) el.style.bottom = vh() - (anchor.closest('#dock') || anchor).getBoundingClientRect().top + 10 + 'px'; else el.style.top = T + 'px';
  el.style.transformOrigin = `${r.left + r.width / 2 - L}px ${T === null ? '100%' : o.x !== undefined ? '0' : '-10px'}`;
  el.animate([{ opacity: 0, transform: 'scale(.88)' }, { opacity: 1, transform: 'none' }], { duration: D(180), easing: 'cubic-bezier(.2,.9,.2,1)' });
  anchor?.setAttribute?.('aria-expanded', 'true'); panel = { key, el, a: anchor }; return el;
}
addEventListener('pointerdown', e => { if (panel && !panel.el.contains(e.target) && !panel.a?.contains?.(e.target)) closePanel(); }, true);
function winList(a) {
  openPanel('win' + a.dataset.app, a, h('div.menu', { style: 'width:372px;max-width:calc(100vw - 24px)' }, a.ws.map(w => h('div.row', { style: 'gap:2px' }, mi(w.title, null, () => { closePanel(); focusW(w); }, { img: APPS[w.app].icon, key: w.min ? 'minimizada' : w.area !== area ? 'área ' + (w.area + 1) : '' }), rb('Fechar ' + w.title, 'x', e => { e.currentTarget.parentNode.remove(); closeW(w); if (!a.ws.length || W.filter(x => x.app === w.app).length < 1) closePanel(); }, '.s.t')))), { label: 'Janelas de ' + APPS[a.dataset.app].n });
}
function dockMenu(a) {
  const id = a.dataset.app, ws = W.filter(w => w.app === id), go = f => () => { closePanel(); f(); };
  openPanel('ctx' + id, a, h('div.menu', { style: 'width:290px' }, mi('Nova janela', 'plus', go(() => launch(id))), ws.length ? [h('span.sep'), ws.map(w => mi(w.title, null, go(() => focusW(w)), { img: APPS[id].icon, key: w.min ? 'minimizada' : '' }))] : null, h('span.sep'),
    mi(S.pins.includes(id) ? 'Tirar da dock' : 'Fixar na dock', 'dock', go(() => { S.pins = S.pins.includes(id) ? S.pins.filter(x => x !== id) : [...S.pins, id]; apply(); })),
    ws.length ? mi(ws.length > 1 ? `Fechar as ${ws.length} janelas` : 'Fechar', 'x', go(() => ws.forEach(closeW)), { bad: true }) : null, KEEP.includes(id) || APPS[id].hide ? null : mi('Desinstalar', 'trash', go(() => uninstall(id)), { bad: true })), { label: 'Opções de ' + APPS[id].n });
}
function deskMenu(e) {
  const go = f => () => { closePanel(); f(); }, V = spaces[area].deskView;
  V.menu(e, [h('span.sep'), mi('Organizar por nome', 'grid', go(() => tidy('name'))), mi('Organizar por tipo', 'grid', go(() => tidy('type'))), h('span.sep'), mi('Abrir arquivos', 'home', go(() => launch('files'))), mi('Trocar papel de parede', 'image', go(() => openSet('Aparência'))), mi('Organizar telas', 'screen', go(() => openSet('Telas'))), mi('Configurações', 'gear', go(() => openSet('Aparência')))]);
}
function newOnDesk(folder) { if (overview) endOverview(); if (wins().some(w => !w.min)) showDesk(); if (!S.deskIcons) set('deskIcons', true); spaces[area].deskView.create(folder); }
function launcher(a) {
  a ||= S.dock === 'names' ? $('.launch') : $('#btApps'); let cat = 'Todos', sel = 0, acts = [];
  const inp = h('input', { placeholder: 'Buscar apps, janelas e arquivos', 'aria-label': 'Buscar', oninput: () => { sel = 0; draw(); }, onkeydown: e => {
    if (e.key === 'Enter') acts[sel]?.f(); else if (/^Arrow/.test(e.key) && acts.length) { const c = inp.value ? 1 : 4; const m = { ArrowDown: c, ArrowUp: -c, ArrowRight: inp.value ? 0 : 1, ArrowLeft: inp.value ? 0 : -1 }[e.key]; if (!m) return; e.preventDefault(); sel = Math.max(0, Math.min(acts.length - 1, sel + m)); mk(); } } });
  const chips = h('div.chips'), out = h('div.lout');
  const mk = () => acts.forEach((x, i) => { x.el.classList.toggle('sel', i === sel); if (i === sel) x.el.scrollIntoView({ block: 'nearest' }); });
  const run = f => () => { closePanel(); f(); };
  const draw = () => {
    const q = inp.value.trim().toLowerCase(); acts = []; out.textContent = ''; chips.hidden = !!q;
    if (!q) { chips.textContent = ''; ['Todos', 'Internet', 'Trabalho', 'Criação', 'Jogos', 'Sistema'].forEach(c => chips.append(h('button.chip', { 'aria-pressed': String(c === cat), onclick: () => { cat = c; sel = 0; draw(); } }, c)));
      const g = h('div.grid4'); Object.entries(APPS).filter(([, A]) => !A.hide && (cat === 'Todos' || A.cat === cat)).forEach(([id, A], i) => { const f = () => launch(id), el = h('button.ap', { onclick: f, oncontextmenu: e => appMenu(e, id) }, img(A.icon), A.n); g.append(el); acts.push({ el, f }); if (S.anim) el.animate([{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }], { duration: D(180), delay: i * D(10), fill: 'backwards', easing: 'ease-out' }); }); out.append(g); return mk(); }
    const group = (t, L) => { if (!L.length) return; out.append(h('div.lab', { style: 'padding:10px 12px 4px' }, t)); L.forEach(([n, s, ic, f, menu]) => { const el = h('button.mi', { style: 'min-height:52px', onclick: f, oncontextmenu: menu }, img(ic, 32), h('span.grow', {}, h('b', { style: 'display:block;font-weight:600' }, n), h('span.dim', {}, s))); out.append(el); acts.push({ el, f }); }); };
    const has = s => s.toLowerCase().includes(q);
    group('Aplicativos', Object.entries(APPS).filter(([, A]) => !A.hide && has(A.n)).map(([id, A]) => [A.n, A.cat, A.icon, () => launch(id), e => appMenu(e, id)]));
    group('Janelas abertas', W.filter(w => has(w.title)).map(w => [w.title, `${APPS[w.app].n}, área ${w.area + 1}`, APPS[w.app].icon, run(() => focusW(w))]));
    group('Arquivos', Object.entries(FS).flatMap(([d, L]) => d === BIN ? [] : L.map(e => [e, d])).filter(([e]) => has(e[0])).slice(0, 4).map(([e, d]) => [e[0], 'Em ' + dirName(d), e[1], run(() => openItem(e))]));
    group('Configurações', findSet(q).slice(0, 5).map(([n, p]) => [n, n === p ? 'Configurações' : p, 'preferences-system', run(() => openSet(p, n))]));
    if (!acts.length) out.append(h('p.dim', { style: 'padding:30px 12px;text-align:center' }, `Nada encontrado para "${inp.value}".`)); mk();
  };
  const el = h('div', { style: 'width:640px;max-width:calc(100vw - 24px);gap:14px' }, h('label.field', {}, svg('search', 19), inp), chips, out, h('div.row', { style: 'padding-top:12px;border-top:1px solid var(--ln)' }, av(36), h('b.grow', { style: 'font-weight:600' }, 'Usuário'), rb('Configurações', 'gear', () => { closePanel(); openSet('Aparência'); }), rb('Bloquear', 'lock', () => { closePanel(); lock(); }), rb('Desligar', 'power', () => { closePanel(); power(); })));
  if (openPanel('apps', a, el, { align: 'left', label: 'Aplicativos' })) { draw(); if (S.dock === 'names') el.style.top = ''; inp.focus(); }
}
