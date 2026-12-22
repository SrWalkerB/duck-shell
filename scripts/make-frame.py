#!/usr/bin/env python3
# Gera a moldura das janelas (tema Aurorae do KWin) e os botões iguais para os apps GTK. Uso: scripts/make-frame.py
import math, pathlib
out = pathlib.Path(__file__).parent.parent / 'duck-shell/system/frame'
# Formas cheias, porque o GTK só recolore preenchimento.
ICON = {'minimize': 'M6.2 11.2h11.6v1.6H6.2z', 'maximize': 'M6.2 6.2h11.6v11.6H6.2zM7.8 7.8v8.4h8.4V7.8z', 'restore': 'M6.2 8.7h9.1v9.1H6.2zM7.8 10.3v5.9h5.9v-5.9zM8.7 6.2h9.1v9.1h-1.6V7.8H8.700z', 'close': 'M8.07 6.93L17.07 15.93 15.93 17.07 6.93 8.07zM15.93 6.93L17.07 8.07 8.07 17.07 6.93 15.93z'}
LOOK = {'Duck': dict(bar='#fdf4ee', ink='#33191c', dim='#6d4a51', hover='#a3213f', ho=.13, shadow='#460a14'), 'DuckDark': dict(bar='#35222b', ink='#f8ecec', dim='#cdb2b8', hover='#a3213f', ho=.38, shadow='#000000')}
# Bolinhas: cor e sinal de cada uma; o sinal só aparece com o mouse em cima.
DOT = {'close': ('#e8604c', 'M4.99 4L10 9.01 9.01 10 4 4.99zM9.01 4L10 4.99 4.99 10 4 9.01z'), 'minimize': ('#eab13d', 'M3.6 6.3h6.8v1.4H3.6z'), 'maximize': ('#5fb85a', 'M4.1 4.1h4.4L4.1 8.500zM9.9 9.9H5.5L9.9 5.500z'), 'restore': ('#5fb85a', 'M6.6 6.6H3L6.6 3zM7.4 7.4H11L7.4 11z')}
GRAY, MARK = '#8f7b80', '#3a1015'
P, DROP, R, TOP = 40, 8, 14, 44  # alcance da sombra, quanto ela desce, canto, altura do título
def glyph(d, c, x, y): return f'<g transform="translate({x} {y})"><path d="{d}" fill="{c}"/></g>'
def stops(c, a, start=0.):
    n = 10  # aproxima uma sombra desfocada
    s = [(start + (1 - start) * i / n, a * (1 - i / n) ** 2.2) for i in range(n + 1)]
    return ''.join(f'<stop offset="{o:.4f}" stop-color="{c}" stop-opacity="{v:.4f}"/>' for o, v in s)
def decoration(k, prefixes):
    b, s, e = k['bar'], k['shadow'], P + R
    W, H = 2 * e + 20, 0
    t, bt, body = P - DROP + TOP, P + DROP + R, 20
    defs, art = '', ''
    for n, (pre, a) in enumerate(prefixes):
        oy = n * 220; x2 = e + 20; ym = oy + t; yb = ym + body
        cy = oy + e  # centro da curva da sombra no canto de cima
        cb = yb + DROP  # centro da curva de baixo
        q = R / e
        def rad(i, cx, y): return f'<radialGradient id="{i}{n}" gradientUnits="userSpaceOnUse" cx="{cx}" cy="{y}" r="{e}">{stops(s, a, q)}</radialGradient>'
        def lin(i, x1, y1, xx, yy): return f'<linearGradient id="{i}{n}" gradientUnits="userSpaceOnUse" x1="{x1}" y1="{y1}" x2="{xx}" y2="{yy}">{stops(s, a)}</linearGradient>'
        defs += rad('tl', e, cy) + rad('tr', x2, cy) + rad('bl', e, cb) + rad('br', x2, cb) + lin('l', P, 0, 0, 0) + lin('r', x2 + R, 0, x2 + e, 0) + lin('t', 0, oy + P, 0, oy) + lin('b', 0, cb + R, 0, cb + e)
        wy = oy + P - DROP  # topo da janela
        def g(name, x, y, w, h, inner): return f'<g id="{pre}-{name}"><rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#000" fill-opacity="0"/>{inner}</g>'
        art += g('topleft', 0, oy, e, t, f'<rect x="0" y="{oy}" width="{e}" height="{e}" fill="url(#tl{n})"/><rect x="0" y="{cy}" width="{P}" height="{ym - cy}" fill="url(#l{n})"/><path d="M{P} {ym}V{wy + R}a{R} {R} 0 0 1 {R} -{R}V{ym}z" fill="{b}"/>')
        art += g('top', e, oy, 20, t, f'<rect x="{e}" y="{oy}" width="20" height="{P}" fill="url(#t{n})"/><rect x="{e}" y="{wy}" width="20" height="{TOP}" fill="{b}"/>')
        art += g('topright', x2, oy, e, t, f'<rect x="{x2}" y="{oy}" width="{e}" height="{e}" fill="url(#tr{n})"/><rect x="{x2 + R}" y="{cy}" width="{P}" height="{ym - cy}" fill="url(#r{n})"/><path d="M{x2} {ym}V{wy}a{R} {R} 0 0 1 {R} {R}V{ym}z" fill="{b}"/>')
        art += g('left', 0, ym, e, body, f'<rect x="0" y="{ym}" width="{P}" height="{body}" fill="url(#l{n})"/>')
        art += g('right', x2, ym, e, body, f'<rect x="{x2 + R}" y="{ym}" width="{P}" height="{body}" fill="url(#r{n})"/>')
        art += g('center', e, ym, 20, body, '')
        art += g('bottomleft', 0, yb, e, bt, f'<rect x="0" y="{yb}" width="{P}" height="{cb - yb}" fill="url(#l{n})"/><path d="M0 {cb}H{e}V{cb + e}H0z" fill="url(#bl{n})"/>')
        art += g('bottom', e, yb, 20, bt, f'<rect x="{e}" y="{yb + R}" width="20" height="{DROP}" fill="{s}" fill-opacity="{a}"/>' + f'<rect x="{e}" y="{cb + R}" width="20" height="{P}" fill="url(#b{n})"/>')
        art += g('bottomright', x2, yb, e, bt, f'<rect x="{x2 + R}" y="{yb}" width="{P}" height="{cb - yb}" fill="url(#r{n})"/><path d="M{x2} {cb}h{e}v{e}h-{e}z" fill="url(#br{n})"/>')
        H = yb + bt
    for n, pre in enumerate(('decoration-maximized', 'decoration-maximized-inactive')): art += f'<rect id="{pre}-center" x="{W + 20 + n * 30}" y="0" width="20" height="20" fill="{b}"/>'; 
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W + 90}" height="{H}" viewBox="0 0 {W + 90} {H}"><defs>{defs}</defs>{art}</svg>'
def button(k, name):
    d, art = ICON[name], ''
    states = {'active': (None, 0, k['ink']), 'inactive': (None, 0, k['dim']), 'hover': (k['hover'], k['ho'], k['ink']), 'hover-inactive': (k['hover'], k['ho'], k['ink']), 'pressed': (k['hover'], k['ho'] + .1, k['ink']), 'pressed-inactive': (k['hover'], k['ho'] + .1, k['ink']), 'deactivated': (None, 0, k['dim']), 'deactivated-inactive': (None, 0, k['dim'])}
    for i, (s, (f, o, c)) in enumerate(states.items()):
        if name == 'close' and f: f, o, c = '#d3304a', 1, '#ffffff'
        y = i * 40
        art += f'<g id="{s}-center"><rect x="0" y="{y}" width="36" height="30" rx="9" fill="{f or "#000"}" fill-opacity="{o}"/>{glyph(d, c, 6, y + 3)}</g>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="36" height="320" viewBox="0 0 36 320">{art}</svg>'
def dot(name, y=0, on=True, sign=False, dark=0):
    c, d = DOT[name]
    s = f'<circle cx="11" cy="{y + 15}" r="7" fill="{c if on else GRAY}" fill-opacity="{1 if on else .5}"/>'
    if dark: s += f'<circle cx="11" cy="{y + 15}" r="7" fill="#000" fill-opacity="{dark}"/>'
    return s + (glyph(d, MARK, 4, y + 8) if sign else '')
def dots(name):
    states = {'active': {}, 'inactive': dict(on=False), 'hover': dict(sign=True), 'hover-inactive': dict(sign=True), 'pressed': dict(sign=True, dark=.18), 'pressed-inactive': dict(sign=True, dark=.18), 'deactivated': dict(on=False), 'deactivated-inactive': dict(on=False)}
    art = ''.join(f'<g id="{s}-center"><rect x="0" y="{i * 40}" width="22" height="30" fill="#000" fill-opacity="0"/>{dot(name, i * 40, **a)}</g>' for i, (s, a) in enumerate(states.items()))
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="22" height="320" viewBox="0 0 22 320">{art}</svg>'
# Um tema para cada estilo e cor: o KWin guarda o desenho pelo nome, então trocar o nome é o que faz mudar na hora.
for name, k, round_ in [(n.replace('Duck', 'DuckDots') if r else n, k, r) for r in (False, True) for n, k in LOOK.items()]:
    edge, width, gap = (13, 22, 0) if round_ else (8, 36, 2)
    d = out / name; d.mkdir(parents=True, exist_ok=True)
    (d / 'decoration.svg').write_text(decoration(k, [('decoration', .34), ('decoration-inactive', .2)]))
    for i in ICON: (d / f'{i}.svg').write_text(dots(i) if round_ else button(k, i))
    rgb = lambda h: ','.join(str(int(h[j:j + 2], 16)) for j in (1, 3, 5)) + ',255'
    (d / 'metadata.desktop').write_text(f'[Desktop Entry]\nName={name}\nX-KDE-PluginInfo-Name={name}\nX-KDE-PluginInfo-License=MIT\n')
    (d / f'{name}rc').write_text(f'[General]\nActiveTextColor={rgb(k["ink"])}\nInactiveTextColor={rgb(k["dim"])}\nTitleAlignment=Center\nTitleVerticalAlignment=Center\nAnimation=100\nShadow=true\n\n[Layout]\nBorderLeft=0\nBorderRight=0\nBorderBottom=0\nTitleEdgeTop=7\nTitleEdgeBottom=7\nTitleEdgeLeft={edge}\nTitleEdgeRight={edge}\nTitleEdgeTopMaximized=7\nTitleEdgeBottomMaximized=7\nTitleEdgeLeftMaximized={edge}\nTitleEdgeRightMaximized={edge}\nTitleBorderLeft=8\nTitleBorderRight=8\nTitleHeight=30\nButtonWidth={width}\nButtonHeight=30\nButtonSpacing={gap}\nButtonMarginTop=0\nExplicitButtonSpacer={width}\nPaddingLeft={P}\nPaddingRight={P}\nPaddingTop={P - DROP}\nPaddingBottom={P + DROP}\n')
for i, d in ICON.items(): (out / f'duck-{i}-symbolic.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><path d="{d}" fill="#2e3436"/></svg>')
def controls(box, btn, img):
    s = f'{box} {{ border-spacing: 2px; }}\n' if box else ''
    s += f'{btn} {{ min-width: 36px; min-height: 30px; padding: 0; margin: 0; border: 0; border-radius: 9px; background: none; box-shadow: none; -gtk-icon-shadow: none; }}\n'
    s += f'{btn}:hover {{ background-color: alpha(#a3213f, .15); }}\n{btn}.close:hover {{ background-color: #d3304a; color: #fff; }}\n'
    return s
g4 = 'windowcontrols > button'
def pictures(btn, img, maxed): return f'{img} {{ opacity: 0; min-width: 0; min-height: 0; margin: 0; padding: 0; }}\n' + ''.join(f'{b} {{ background-image: -gtk-recolor(url("duck-{i}-symbolic.svg")); background-size: 24px 24px; background-position: center; background-repeat: no-repeat; }}\n' for b, i in ((f'{btn}.minimize', 'minimize'), (f'{btn}.maximize', 'maximize'), (f'{maxed} {btn}.maximize', 'restore'), (f'{btn}.close', 'close')))
css4 = controls('windowcontrols', g4, '') + pictures(g4, f'{g4} > image', 'window.maximized')
def colors(k, win, side): return ''.join(f'  --{a}: {b};\n' for a, b in dict(**{'accent-bg-color': '#a3213f', 'window-bg-color': win, 'view-bg-color': win, 'headerbar-bg-color': k['bar'], 'headerbar-backdrop-color': k['bar'], 'sidebar-bg-color': side, 'sidebar-backdrop-color': side, 'window-fg-color': k['ink'], 'view-fg-color': k['ink'], 'headerbar-fg-color': k['ink'], 'sidebar-fg-color': k['ink']}).items())
theme = ':root {\n' + colors(LOOK['Duck'], '#fffdfb', '#fdf4ee') + '}\n@media (prefers-color-scheme: dark) { :root {\n' + colors(LOOK['DuckDark'], '#2a1a22', '#35222b') + '} }\n'
(out / 'gtk4.css').write_text(css4 + theme)
g3 = 'headerbar button.titlebutton'
css3 = controls('', g3, '') + pictures(g3, f'{g3} image', 'window.maximized')
(out / 'gtk3.css').write_text(css3)
# As mesmas bolinhas nos apps GTK. Aqui são imagens prontas, sem recolorir.
def picture(name, **a): return f'<svg xmlns="http://www.w3.org/2000/svg" width="22" height="30" viewBox="0 0 22 30">{dot(name, **a)}</svg>'
(out / 'duck-dot-off.svg').write_text(picture('close', on=False))
for i in DOT:
    if i != 'restore': (out / f'duck-dot-{i}.svg').write_text(picture(i))
    (out / f'duck-dot-{i}-on.svg').write_text(picture(i, sign=True))
def dotted(box, btn, img, maxed):
    s = f'{box} {{ border-spacing: 0; margin: 0 7px; }}\n' if box else ''
    s += f'{btn}, {btn}:hover, {btn}:active {{ min-width: 22px; min-height: 30px; padding: 0; margin: 0; border: 0; border-radius: 0; background: none; box-shadow: none; -gtk-icon-shadow: none; }}\n'
    s += f'{img} {{ opacity: 0; min-width: 0; min-height: 0; margin: 0; padding: 0; }}\n'
    def put(sel, f): return f'{sel} {{ background-image: url("duck-dot-{f}.svg"); background-size: 22px 30px; background-position: center; background-repeat: no-repeat; }}\n'
    for i in ('minimize', 'maximize', 'close'): s += put(f'{btn}.{i}', i) + put(f'{btn}.{i}:backdrop', 'off') + put(f'{btn}.{i}:hover', f'{i}-on')
    return s + put(f'{maxed} {btn}.maximize:hover', 'restore-on') + f'{btn}:active {{ filter: brightness(.82); }}\n'
(out / 'gtk4-dots.css').write_text(dotted('windowcontrols', g4, f'{g4} > image', 'window.maximized') + theme)
(out / 'gtk3-dots.css').write_text(dotted('', g3, f'{g3} image', 'window.maximized').replace(' filter: brightness(.82);', ' opacity: .82;'))
