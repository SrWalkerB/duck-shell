// Desinstalar apps. No shell de verdade quem tira é o sistema (Flatpak, dnf ou pacman); aqui o app só some do teste.
const KEEP = ['files', 'term', 'set'], USED = { web: 'seu navegador', mail: 'seu app de e-mail', edit: 'seu editor de texto', sp: 'seu app de música', cal: 'seu calendário' };
const gone = id => S.gone.includes(id), appSize = id => 120 + APPS[id].n.length * 37;
function syncGone() { for (const [id, A] of Object.entries(APPS)) { A.own ??= !!A.hide; A.hide = A.own || gone(id); } if (S.gone.length) { S.pins = S.pins.filter(a => !gone(a)); bg = bg.filter(b => !gone(b.id)); } }
function refreshSet() { setIdx = null; W.filter(w => w.app === 'set').forEach(w => { const o = w.el.querySelector('.set'), t = o.scrollTop; w.go(w.page); o.scrollTop = t; }); }
function uninstall(id) {
  const A = APPS[id], n = W.filter(w => w.app === id).length, run = n || bg.some(b => b.id === id); let data = false; if (KEEP.includes(id) || gone(id)) return;
  const t = toggle('Apagar também os dados', () => data, v => { data = v; watchers.forEach(f => f()); });
  ask(`Desinstalar ${A.n}?`, [`Libera ${appSize(id)} MB.`, run && (n > 1 ? ` As ${n} janelas abertas serão fechadas.` : n ? ' A janela aberta será fechada.' : ' Ele está rodando em segundo plano e será encerrado.'), USED[id] && ` Hoje é ${USED[id]}; depois você escolhe outro.`], 'Desinstalar', () => {
    if (W.some(w => w.app === id && w.dirty)) return say('x', `Salve o que está aberto no ${A.n} antes`);
    say('trash', `Desinstalando ${A.n}…`); W.filter(w => w.app === id).forEach(closeW);
    setTimeout(() => { S.gone = [...new Set([...S.gone, id])]; S.custom = S.custom.filter(a => a !== id); apply(); refreshSet(); say('check', `${A.n} desinstalado${data ? ', com os dados' : ''}`); }, 900);
  }, { more: h('div.ln', { style: 'padding:14px 0 0' }, h('div.grow', {}, h('b', {}, 'Apagar também os dados'), h('span.dim', {}, 'Conta, histórico e ajustes deste app')), t) });
}
const reinstall = id => { S.gone = S.gone.filter(a => a !== id); apply(); refreshSet(); say('check', `${APPS[id].n} voltou`); };
const uninstallRow = id => KEEP.includes(id) ? row('Desinstalar', 'Faz parte do sistema e não pode ser removido') : row('Desinstalar', 'Fecha e remove o app do PC', btn('Desinstalar', () => uninstall(id), '.sm.bad'));
const goneList = () => S.gone.length ? sect('Desinstalados no teste', box(...S.gone.map(id => row(APPS[id].n, 'Só existe no protótipo, para você poder testar de novo', btn('Trazer de volta', () => reinstall(id), '.sm'))))) : '';
function appMenu(ev, id) { // botão direito na tela de apps
  ev.preventDefault(); ev.stopPropagation(); const go = f => () => { closePanel(); f(); };
  openPanel('app' + id, null, h('div.menu', { style: 'width:260px' }, mi('Abrir', 'window', go(() => launch(id))), mi(S.pins.includes(id) ? 'Tirar da dock' : 'Fixar na dock', 'dock', go(() => { S.pins = S.pins.includes(id) ? S.pins.filter(x => x !== id) : [...S.pins, id]; apply(); })), mi('Avisos e permissões', 'gear', go(() => openSet('Apps instalados', APPS[id].n))), !KEEP.includes(id) && [h('span.sep'), mi('Desinstalar', 'trash', go(() => uninstall(id)), { bad: true })]), { x: ev.clientX, y: ev.clientY, label: 'Opções de ' + APPS[id].n });
}
