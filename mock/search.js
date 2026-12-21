// Busca rápida no centro da tela (Super + Espaço no real).
const plain = s => s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
const ACTIONS = [
  ['Bloquear a tela', 'lock', 'travar sair', () => lock()], ['Desligar ou reiniciar', 'power', 'suspender encerrar sair', () => power()], ['Nova pasta na área de trabalho', 'folder', 'criar diretorio', () => newOnDesk(true)], ['Novo arquivo na área de trabalho', 'paste', 'criar texto documento', () => newOnDesk(false)], ['Capturar a tela', 'camera', 'print foto video gravar', () => capture()],
  ['Trocar entre claro e escuro', 'moon', 'tema modo noite dark', () => set('theme', document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark')],
  ['Ligar ou desligar o não perturbe', 'bell', 'avisos silencio notificacoes', () => { set('dnd', !S.dnd); say('bell', S.dnd ? 'Não perturbe ligado' : 'Não perturbe desligado'); }],
  ['Esconder ou mostrar a dock', 'dock', 'ocultar automatica sempre visivel mais tela', () => set('hide', S.hide === 'auto' ? 'never' : 'auto')],
  ['Mostrar a área de trabalho', 'desk', 'minimizar todas esconder janelas voltar', () => showDesk()],
  ['Ver todas as janelas', 'grid', 'visao geral areas', () => startOverview()],
];
const say = (ic, t) => osd(h('div.row', { style: 'justify-content:center;font-weight:600' }, svg(ic, 20), t));
function calcText(s) { // "12*3,5" vira 42; devolve null se não for conta
  if (!/^[\d\s.,+\-*/x×÷−%]+$/.test(s) || !/\d\s*[+\-*/x×÷−%]\s*\d|\d\s*%/.test(s)) return null;
  try { const v = calcExpr(s.replace(/[*x]/g, '×').replace(/\//g, '÷').replace(/-/g, '−')); return Number.isFinite(v) ? v.toLocaleString('pt-BR', { maximumFractionDigits: 6 }) : null; } catch { return null; }
}
function searchAll(raw) { // [nome, detalhe, ícone, ação, peso]; nome que começa com o texto vem antes
  const q = plain(raw.trim()); if (!q) return []; const out = [];
  const rank = (n, extra) => { const p = plain(n); return p.startsWith(q) ? 0 : p.split(/[\s./]+/).some(x => x.startsWith(q)) ? 1 : q.length > 1 && p.includes(q) ? 2 : extra && q.length > 1 && plain(extra).split(' ').some(x => x.startsWith(q)) ? 3 : -1; };
  const add = (base, n, s, ic, f, extra) => { const r = rank(n, extra); if (r >= 0) out.push([n, s, ic, f, r * 10 + base]); };
  W.forEach(w => add(1, w.title, `Janela aberta, área ${w.area + 1}${w.min ? ', minimizada' : ''}`, APPS[w.app].icon, () => focusW(w), APPS[w.app].n));
  Object.entries(APPS).forEach(([id, A]) => A.hide || add(0, A.n, 'Aplicativo', A.icon, () => launch(id), A.cat));
  ACTIONS.forEach(([n, i, k, f]) => add(2, n, 'Ação', '~' + i, f, k));
  setIndex().forEach(([n, p, k]) => add(n === p ? 3 : 5, n, n === p ? 'Configurações' : 'Configurações, ' + p, '~' + PAGES[p].i, () => openSet(p, n), k));
  Object.entries(FS).forEach(([d, L]) => d === BIN || L.forEach(e => add(4, e[0], 'Em ' + dirName(d), e[1], () => openItem(e))));
  return out.sort((a, b) => a[4] - b[4]);
}
function quickSearch() {
  let acts = [], sel = 0;
  const list = h('div.qs-list', { id: 'qsList', role: 'listbox', 'aria-label': 'Resultados' });
  const inp = h('input', { placeholder: 'Buscar ou fazer uma conta', 'aria-label': 'Busca rápida', role: 'combobox', 'aria-expanded': 'false', 'aria-controls': 'qsList', autocomplete: 'off', spellcheck: 'false', oninput: () => { sel = 0; draw(); }, onkeydown: e => {
    if (e.key === 'Enter') { e.preventDefault(); acts[sel]?.f(); }
    const d = e.key === 'ArrowDown' || (e.key === 'Tab' && !e.shiftKey) ? 1 : e.key === 'ArrowUp' || e.key === 'Tab' ? -1 : 0; if (!d) return; e.preventDefault(); if (acts.length) { sel = (sel + d + acts.length) % acts.length; mark(); } } });
  const mark = () => { acts.forEach((x, i) => { x.el.classList.toggle('sel', i === sel); x.el.setAttribute('aria-selected', String(i === sel)); if (i === sel) x.el.scrollIntoView({ block: 'nearest' }); }); acts[sel] ? inp.setAttribute('aria-activedescendant', acts[sel].el.id) : inp.removeAttribute('aria-activedescendant'); };
  const draw = () => {
    const H = list.offsetHeight, q = inp.value.trim(), sum = calcText(q), L = searchAll(q).slice(0, sum ? 3 : 6);
    if (sum) L.unshift([sum, 'Resultado. Enter copia', '~plus', () => navigator.clipboard?.writeText(sum).then(() => say('check', `${sum} copiado`), () => say('x', 'Não deu para copiar')), 0]);
    if (q && !sum) L.push([`Pesquisar "${q}" na web`, 'Abre no Firefox', '~search', () => openApp('web', { q }), 99]);
    acts = L.map(([n, s, ic, f], i) => { const run = () => { closePanel(true); f(); }, el = h('button.mi' + (sum && !i ? '.sum' : ''), { id: 'qs' + i, role: 'option', tabindex: '-1', onclick: run, onpointermove: e => { if ((e.movementX || e.movementY) && sel !== i) { sel = i; mark(); } } }, ic[0] === '~' ? h('span.qs-ic', {}, svg(ic.slice(1), 19)) : img(ic, 34), h('b.grow.cut', {}, n), h('span.dim', {}, s)); return { el, f: run }; });
    list.replaceChildren(...acts.map(a => a.el)); list.hidden = !acts.length; inp.setAttribute('aria-expanded', String(!!acts.length)); mark();
    const N = list.offsetHeight; if (N !== H) list.animate([{ height: H + 'px' }, { height: N + 'px' }], { duration: D(130), easing: 'cubic-bezier(.2,.8,.2,1)' });
  };
  const el = h('div.qs', {}, h('label.qs-in', {}, svg('search', 26, 1.8), inp), list); list.hidden = true;
  if (openPanel('search', null, el, { center: true, label: 'Busca rápida' })) inp.focus();
}
