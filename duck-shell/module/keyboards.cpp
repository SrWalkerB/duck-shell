#include "keyboards.h"
#include <QCollator>
#include <QFile>
#include <QHash>
#include <QSettings>
#include <QStandardPaths>
#include <QtEndian>
using namespace Qt::StringLiterals;

// O arquivo de traduções é uma tabela: quantas frases, onde estão as originais e onde estão as traduzidas.
// Lido direto porque o idioma do shell pode não ser o do sistema. Os originais já são em inglês.
static QHash<QByteArray, QString> translated(const QString &lang) {
    QHash<QByteArray, QString> r; QFile f(u"/usr/share/locale/%1/LC_MESSAGES/xkeyboard-config.mo"_s.arg(lang == u"pt" ? u"pt_BR"_s : lang));
    if (lang == u"en" || !f.open(QIODevice::ReadOnly)) return r;
    const auto d = f.readAll(); const quint64 size = d.size();
    auto num = [&](quint64 at) -> quint64 { return at + 4 <= size ? qFromLittleEndian<quint32>(d.constData() + at) : 0; };
    auto text = [&](quint64 at) { const auto len = num(at), from = num(at + 4); return from + len <= size ? d.mid(from, len) : QByteArray(); };
    if (num(0) != 0x950412de) return r;
    const auto count = num(8), from = num(12), to = num(16);
    for (quint64 i = 0; i < count && from + i * 8 < size; i++) if (const auto t = text(to + i * 8); !t.isEmpty()) r.insert(text(from + i * 8), QString::fromUtf8(t));
    return r;
}

QVariantList Keyboards::all(const QString &lang) const {
    QFile f(u"/usr/share/X11/xkb/rules/evdev.lst"_s); if (!f.open(QIODevice::ReadOnly)) return {};
    const auto names = translated(lang); struct One { QString code, variant, name; }; QList<One> found; QByteArray part;
    for (const auto &raw : f.readAll().split('\n')) {
        const auto line = raw.trimmed(); if (line.startsWith('!')) { part = line.mid(1).trimmed(); continue; }
        const auto gap = line.indexOf(' '); if (gap < 0 || (part != "layout" && part != "variant")) continue;
        const auto id = line.left(gap); auto rest = line.mid(gap).trimmed(); One k;
        if (part == "layout") k.code = QString::fromUtf8(id); // "br   Portuguese (Brazil)"
        else { const auto dots = rest.indexOf(": "); if (dots < 0) continue; k.variant = QString::fromUtf8(id); k.code = QString::fromUtf8(rest.left(dots)); rest = rest.mid(dots + 2); } // "nodeadkeys   br: Portuguese (…)"
        if (k.code == u"custom") continue;
        k.name = names.value(rest, QString::fromUtf8(rest)); found << k;
    }
    QCollator by{QLocale(lang)}; by.setCaseSensitivity(Qt::CaseInsensitive);
    std::stable_sort(found.begin(), found.end(), [&](const One &a, const One &b) { return by.compare(a.name, b.name) < 0; });
    QVariantList r; for (const auto &k : found) r << QVariantMap{{u"code"_s, k.code}, {u"variant"_s, k.variant}, {u"name"_s, k.name}};
    return r;
}

QVariantList Keyboards::current() const {
    QSettings s(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + u"/kxkbrc"_s, QSettings::IniFormat);
    const auto codes = s.value(u"Layout/LayoutList"_s).toStringList(), variants = s.value(u"Layout/VariantList"_s).toStringList();
    QVariantList r; for (int i = 0; i < codes.size(); i++) if (!codes[i].isEmpty()) r << QVariantMap{{u"code"_s, codes[i]}, {u"variant"_s, variants.value(i)}};
    return r;
}
