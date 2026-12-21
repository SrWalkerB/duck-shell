// Boas-vindas: passos dentro da janela "Comece aqui", só no primeiro uso. A tela em volta continua livre para usar.
function introSteps(el, w) {
  let i = 0; const root = h('div.intro');
  const field = (n, s, c) => h('div.ln', {}, h('div.grow', {}, h('b', {}, n), s && h('span.dim', {}, s)), c);
  const steps = [
    ['Teclado e internet', 'Se já estiver certo, é só seguir.', () => [box(field('Idioma do teclado', 'Dá para ter mais de um e trocar pela barra', pick('Idioma do teclado', Object.entries(LAYS), () => S.kb, v => { if (!S.kbs.includes(v)) S.kbs = [...S.kbs, v]; set('kb', v); })), field('Testar', '', h('input.tx', { placeholder: 'ç ã é ?', 'aria-label': 'Testar o teclado' }))), sect('Rede sem fio', netList())]],
    ['Escolha o visual', 'A tela muda na hora.', () => [h('div.pics', {}, pic('theme', 'light', 'Claro', themePic(0)), pic('theme', 'dark', 'Escuro', themePic(1)), pic('theme', 'auto', 'Automático', themePic(2))), sect('Cor de destaque', colorPick()), sect('Papel de parede', wallPick())]],
    ['Dock e janelas', 'Com nomes, a dock mostra só o que está aberto. A prévia usa apps de exemplo.', () => [h('div.pics', {}, pic('dock', 'icons', 'Só ícones', dockPic(false), '.w'), pic('dock', 'names', 'Ícones com nomes', dockPic(true), '.w')), box(field('Botões da janela', 'Minimizar, maximizar e fechar', seg('wbSide', [['right', 'Direita'], ['left', 'Esquerda']], 'Lado dos botões')), field('Estilo dos botões', '', seg('wbLook', [['icons', 'Ícones'], ['dots', 'Bolinhas']], 'Estilo dos botões')), field('Animações', '', tg('anim', 'Animações')))]],
    ['Quatro atalhos para começar', 'O resto está em Configurações, Atalhos.', () => [box(...[['apps', 'Todos os apps'], ['find', 'Buscar qualquer coisa'], ['over', 'Ver todas as janelas'], ['tab', 'Trocar de janela']].map(([id, t]) => field(t, '', h('kbd', {}, keyOf(id, allKeys().find(k => k[0] === id)[2]))))), h('p.dim', {}, 'Tudo o que você escolheu pode mudar depois. Clique com o botão direito na área de trabalho para achar as Configurações.')]],
  ];
  const end = () => { S.welcomed = true; apply(); el.replaceChildren(); welcome(el, w); w.setTitle('Comece aqui'); el.firstChild.animate([{ opacity: 0, transform: 'translateY(10px)' }, { opacity: 1, transform: 'none' }], { duration: D(240), easing: 'cubic-bezier(.2,.8,.2,1)' }); };
  const view = h('div.introV'), dots = h('div.row.grow', { style: 'justify-content:center;gap:7px', role: 'img' }, steps.map(() => h('i.dot'))), back = btn('Voltar', () => go(-1)), skip = btn('Pular', end), next = btn('Continuar', () => i === steps.length ? end() : go(1), '.p'), foot = h('div.row.introF', {}, back, dots, skip, next);
  const hello = () => h('div.pg.hello', {}, h('span.mark', {}, svg('grid', 40, 1.8)), h('h2', {}, 'Bem-vindo'), h('p.dim', {}, 'Vamos deixar o computador do seu jeito.'), btn('Começar', () => go(1), '.p.big'));
  const go = d => {
    i = Math.max(0, Math.min(steps.length, i + d)); const old = view.lastElementChild, last = i === steps.length, [t, s, f] = steps[i - 1] || [], pg = i ? h('div.pg', {}, h('div', {}, h('h2', {}, t), h('p.dim', { style: 'margin-top:4px' }, s)), h('div.col.introB', {}, ...f())) : hello();
    view.append(pg); foot.style.visibility = i ? '' : 'hidden'; next.textContent = last ? 'Começar a usar' : 'Continuar'; skip.hidden = last; dots.setAttribute('aria-label', `Passo ${i} de ${steps.length}`); [...dots.children].forEach((x, n) => x.classList.toggle('on', n === i - 1));
    const o = { duration: D(320), easing: 'cubic-bezier(.3,.7,.2,1)' };
    if (old) { old.inert = true; old.animate([{ transform: 'none', opacity: 1 }, { transform: `translateX(${-d * 100}%)`, opacity: 0 }], { ...o, fill: 'forwards' }).onfinish = () => old.remove(); pg.animate([{ transform: `translateX(${d * 100}%)`, opacity: 0 }, { transform: 'none', opacity: 1 }], o); if (i && i === d) foot.animate([{ opacity: 0 }, { opacity: 1 }], o); }
    else [...pg.children].forEach((c, n) => c.animate([{ opacity: 0, transform: 'translateY(18px)' }, { opacity: 1, transform: 'none' }], { duration: D(420), delay: D(80 + n * 80), fill: 'backwards', easing: 'cubic-bezier(.2,.8,.2,1)' }));
    (i ? next : pg.querySelector('.btn')).focus({ preventScroll: true });
  };
  root.append(view, foot);
  el.replaceChildren(root); w.title = 'Boas-vindas'; go(0);
}
function intro() { const w = W.find(w => w.app === 'hi'); if (w) { focusW(w); introSteps(w.body, w); w.setTitle('Boas-vindas'); } else openApp('hi', { intro: true }); }
