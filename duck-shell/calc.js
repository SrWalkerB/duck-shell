.pragma library
// Conta escrita na busca: "12*3,5", "(2+3)/4", "200-10%". Devolve o resultado em texto, ou "" se não for uma conta.
// point: o que separa os decimais no idioma da pessoa. Em inglês, "1,500" é mil e quinhentos, mas "3,5" ainda vale como três e meio.
function run(raw, point) {
    let s = raw.replace(/\s+/g, "").replace(/[x×]/g, "*").replace(/÷/g, "/").replace(/−/g, "-");
    if (!/^[\d.,+\-*\/%()^]+$/.test(s) || !/\d[%)]*[+\-*\/^]\(*-?\(*\.?,?\d|\d%$/.test(s)) return "";
    if (point === ".") s = s.replace(/,(?=\d{3}(?!\d))/g, "").replace(/,/g, ".");
    else if (s.includes(",")) s = s.replace(/\./g, "").replace(/,/g, ".");
    let at = 0;
    function atom() {
        if (s[at] === "-") { at++; return -atom(); }
        if (s[at] === "+") { at++; return atom(); }
        let v;
        if (s[at] === "(") { at++; v = sum(); if (s[at++] !== ")") throw 0; }
        else { const m = /^(\d+\.?\d*|\.\d+)/.exec(s.slice(at)); if (!m) throw 0; at += m[0].length; v = +m[0]; }
        if (s[at] === "^") { at++; v = Math.pow(v, atom()); }
        return v;
    }
    function part() { let v = atom(), pct = false; if (s[at] === "%") { at++; v /= 100; pct = true; } while (s[at] === "*" || s[at] === "/") { const op = s[at++]; let w = atom(); if (s[at] === "%") { at++; w /= 100; } v = op === "*" ? v * w : v / w; pct = false; } return [v, pct]; }
    function sum() { let v = part()[0]; while (s[at] === "+" || s[at] === "-") { const op = s[at++], p = part(), w = p[1] ? v * p[0] : p[0]; v = op === "+" ? v + w : v - w; } return v; } // 200-10% tira 10% de 200
    try { const v = sum(); if (at !== s.length || !isFinite(v)) return ""; const p = String(+v.toPrecision(12)); const dot = point === "." ? "." : ",", group = dot === "." ? "," : "."; if (p.includes("e")) return p.replace(".", dot); const n = p.split("."); return n[0].replace(/\B(?=(\d{3})+$)/g, group) + (n[1] ? dot + n[1] : ""); } catch (e) { return ""; }
}
