#!/usr/bin/env python3
"""Teclados: adicionar, arrastar, tirar, usar e o limite de quatro: scripts/test-keyboard.py VM [PASTA para guardar fotos]"""
from duck import *
out = sys.argv[2] if len(sys.argv) > 2 else ""
def kx(k): return sh(f"kreadconfig6 --file kxkbrc --group Layout --key {k}")
def kwin(): return [x[0] for x in json.loads(sh("busctl --user --json=short call org.kde.keyboard /Layouts org.kde.KeyboardLayouts getLayoutsList") or '{"data":[[]]}')["data"][0]]
def using(): return json.loads(sh("busctl --user --json=short call org.kde.keyboard /Layouts org.kde.KeyboardLayouts getLayout") or '{"data":[-1]}')["data"][0]
def photo(name):
    if out: duck("shot", f"{out}/{name}.png")
def keep(codes, variants): sh(f"w() {{ kwriteconfig6 --file kxkbrc --group Layout --key \"$@\"; }}; w VariantList '{variants}'; w Use true; w LayoutList ''; kwriteconfig6 --notify --file kxkbrc --group Layout --key LayoutList {codes}")
row = lambda i: 233 + 54 * i  # altura de cada teclado da lista
X = 1237

keep("us,br", "alt-intl,"); fresh()
duck("ipc", "open", "settings", "keyboard"); time.sleep(1.3); photo("1-lista")
eq("a lista mostra os nomes em português", [l["name"] for l in status()["layouts"]], ["Inglês (EUA, intern. alt.)", "Português (Brasil)"])
do("click", 637, row(2) - 3, "sleep", .8, "text", "alem", "sleep", .6); photo("2-busca")
do("key", "ret", "sleep", 1.5)
eq("Enter adiciona o primeiro da busca", (kx("LayoutList"), kx("VariantList")), ("us,br,de", "alt-intl,,"))
eq("o KWin passa a usar os três", until(kwin, ["us", "br", "de"]), ["us", "br", "de"])
photo("3-tres")
do("drag", 700, row(2), 700, row(1) - 6, "sleep", 1.5); eq("arrastar troca a ordem", kx("LayoutList"), "us,de,br")
do("drag", 700, row(0), 700, row(2) + 60, "sleep", 1.5); eq("arrastar além do fim para no último", kx("LayoutList"), "de,br,us"); do("drag", 700, row(2), 700, row(0) - 90, "sleep", 1.5); eq("e volta ao começo", kx("LayoutList"), "us,de,br")
do("drag", 700, row(1), 700, row(1) + 12, "sleep", 1.2); eq("soltar no mesmo lugar não muda nada", kx("LayoutList"), "us,de,br")
do("click", X, row(1), "sleep", 1.5); eq("tirar deixa os outros", (kx("LayoutList"), kx("VariantList")), ("us,br", "alt-intl,"))
eq("e o KWin acompanha", until(kwin, ["us", "br"]), ["us", "br"])
do("click", 700, row(1), "sleep", 1); eq("clicar em um passa a usá-lo", until(using, 1), 1)
eq("a barra mostra o que está valendo", status()["layouts"][status()["layout"]]["tag"], "BR")
do("click", 637, row(2) - 3, "sleep", .8, "text", "qqqzzz", "sleep", .4); photo("4-nada")
do("key", "esc", "sleep", .6, "click", 637, row(2) - 3, "sleep", .8, "key", "esc", "sleep", .5)
eq("Esc fecha a busca sem mudar nada", kx("LayoutList"), "us,br")
for word in ["fran", "espanhol"]: do("click", 637, row(len(kwin())) - 3, "sleep", .8, "text", word, "sleep", .5, "key", "ret", "sleep", 1.5)
eq("até quatro teclados", kx("LayoutList"), "us,br,fr,es"); photo("5-quatro")
do("click", 637, row(4) - 3, "sleep", .8); eq("com quatro o botão some", kx("LayoutList"), "us,br,fr,es")
do("click", 700, row(1), "sleep", .8, "click", 900, 530, "sleep", .3, "key", "apostrophe", "key", "a", "sleep", .3); photo("6-teste")
keep("us,br", "alt-intl,"); time.sleep(1); fresh()
eq("o nome da barra vem da nossa lista", [l["tag"] for l in status()["layouts"]], ["US", "BR"])
end()
