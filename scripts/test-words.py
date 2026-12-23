#!/usr/bin/env python3
"""Confere as traduções, sem VM: scripts/test-words.py [missing]. Toda frase do shell precisa existir em lang/en.json e lang/es.json, com os mesmos %1."""
import json, re, sys
from pathlib import Path
SHELL = Path(__file__).resolve().parent.parent / "duck-shell"; bad = []
STR = re.compile(r'//[^\n]*|/\*.*?\*/|"((?:[^"\\\n]|\\.)*)"|\'((?:[^\'\\\n]|\\.)*)\'|`((?:[^`\\]|\\.)*)`', re.S)
def spans(text, call): # onde começa e termina o que está dentro dos parênteses de cada chamada
    for m in re.finditer(call, text):
        depth, i, quote = 1, m.end(), ""
        while depth and i < len(text):
            c = text[i]
            if c == "\\": i += 1
            elif quote: quote = "" if c == quote else quote
            elif c == '"': quote = c
            else: depth += (c == "(") - (c == ")")
            i += 1
        yield m.end(), i
def plain(t): return t.replace('\\"', '"').replace("\\n", "\n")
used, loose = {}, []
own = {"Welcome.qml": {"Olá"}, "QuickPanel.qml": {"Bluetooth"}, "Settings.qml": {"Bluetooth", "Duck Shell", "Terminal"}, "Pages.qml": {"Bluetooth"}} # palavras que ficam no próprio idioma
for f in sorted([*SHELL.glob("*.qml"), *SHELL.glob("module/*.cpp")]):
    text = f.read_text(); inside = list(spans(text, r"(?<![\w.])say\((?!const)" if f.suffix == ".cpp" else r"\bqsTr\("))
    for m in STR.finditer(text):
        t = next((g for g in m.groups() if g is not None), None)
        if t is None: continue
        before = text[text.rfind("\n", 0, m.start()) + 1:m.start()]
        if any(a <= m.start() < b for a, b in inside): used.setdefault(plain(t), f.name)
        elif re.search("[À-ÿ]", re.sub(r"\$\{[^}]*\}", "", t).replace("×", "")) and t not in own.get(f.name, ()) and not re.search(r"console\.warn|qWarning|fputs", before) and "--why" not in t: loose.append(f"{f.name}: {t[:90]}")
        elif f.suffix == ".qml" and re.search(r"[a-z]{3}", t) and t not in own.get(f.name, ()) and (re.search(r"\b(text|title|detail|note|hint|placeholder|label): *$", before) and re.match(r"[A-Za-z]", t) or re.fullmatch(r" [a-z]{4,}s?", t)): loose.append(f"{f.name}: {t[:90]}") # sem acento, mas vai para a tela
words = {l: json.loads((SHELL / f"lang/{l}.json").read_text()) for l in ("en", "es")}
if sys.argv[1:] == ["missing"]: print(json.dumps([k for k in used if any(k not in w for w in words.values())], ensure_ascii=False, indent=0)); sys.exit()
for l, w in words.items():
    bad += [f"{l}: falta ({used[k]}) {k}" for k in used if not w.get(k)]
    bad += [f"{l}: sobra {k}" for k in w if k not in used]
    bad += [f"{l}: %1 diferente em {k}" for k in used if w.get(k) and sorted(re.findall(r"%\d", k)) != sorted(re.findall(r"%\d", w[k]))]
    sed = (SHELL / f"lang/{l}.sed").read_text(); source = "".join((SHELL / p).read_text() for p in ("system/switcher/contents/ui/main.qml", "system/lock/contents/lockscreen/LockScreen.qml"))
    bad += [f"{l}.sed: não achei {a}" for a in re.findall(r"^s/(.*?)/", sed, re.M) if a not in source]
bad += ["sem tradução: " + x for x in loose]
print("\n".join(bad) or f"ok   {len(used)} frases em {', '.join(words)}"); sys.exit(bool(bad))
