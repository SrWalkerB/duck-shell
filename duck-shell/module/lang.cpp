#include "lang.h"
#include <QCollator>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <locale.h>
using namespace Qt::StringLiterals;

Lang *Lang::create(QQmlEngine *, QJSEngine *) { static auto one = new Lang; QJSEngine::setObjectOwnership(one, QJSEngine::CppOwnership); return one; }

static QString ofSystem() { // vazio quando ninguém escolheu um idioma na instalação do sistema
    for (const auto v : {"LANGUAGE", "LC_ALL", "LC_MESSAGES", "LANG"}) if (const auto s = qEnvironmentVariable(v).section(':', 0, 0).section('.', 0, 0).section('@', 0, 0); !s.isEmpty() && s != u"C" && s != u"POSIX") return s.contains('_') ? s : QLocale(s).name();
    return {};
}
QString Lang::session() const { const auto s = ofSystem(); return s.isEmpty() ? u"en_US"_s : s; }
bool Lang::ours(const QString &code) const { return code == u"pt" || QFile::exists(dir + '/' + code + u".json"_s); }
void Lang::use(const QString &wanted, const QUrl &folder) {
    dir = folder.toLocalFile(); const auto sys = ofSystem(); chosen = !wanted.isEmpty() ? wanted : sys.isEmpty() ? u"pt_BR"_s : sys;
    const auto code = chosen.section('_', 0, 0); now = ours(code) ? code : u"en"_s; locale = now == code ? chosen : u"en_US"_s;
    // Sem as regras do idioma, os programas usam "C", que já é em inglês.
    const auto l = newlocale(LC_ALL_MASK, (chosen + u".UTF-8"_s).toUtf8().constData(), nullptr); apps = l || code == u"en"; if (l) freelocale(l);
    // Fora da lista de tradutores enquanto muda: outra linha de execução pode estar lendo.
    QCoreApplication::removeTranslator(&words); words.all.clear();
    if (QFile f(dir + '/' + now + u".json"_s); f.open(QIODevice::ReadOnly)) {
        const auto o = QJsonDocument::fromJson(f.readAll()).object();
        for (auto i = o.begin(); i != o.end(); ++i) words.all.insert(i.key().toUtf8(), i.value().toString());
    }
    QCoreApplication::installTranslator(&words);
    if (const auto e = qmlEngine(this)) e->retranslate();
    emit changed();
}
QVariantList Lang::list() const {
    static const char *known[] = {"pt_BR", "pt_PT", "en_US", "en_GB", "es_ES", "es_MX", "es_AR", "ar_EG", "bg_BG", "bn_BD", "ca_ES", "cs_CZ", "da_DK", "de_DE", "el_GR", "et_EE", "eu_ES", "fa_IR", "fi_FI", "fr_FR", "fr_CA", "gl_ES", "he_IL", "hi_IN", "hr_HR", "hu_HU", "id_ID", "it_IT", "ja_JP", "ko_KR", "lt_LT", "lv_LV", "nb_NO", "nl_NL", "pl_PL", "ro_RO", "ru_RU", "sk_SK", "sl_SI", "sr_RS", "sv_SE", "th_TH", "tr_TR", "uk_UA", "vi_VN", "zh_CN", "zh_TW"};
    struct One { QString id, name, place, words; bool ours; }; QList<One> l; QStringList ids; for (auto k : known) ids << QString::fromLatin1(k);
    if (!ids.contains(chosen)) ids.prepend(chosen);
    for (const auto &id : ids) {
        const QLocale q(id); auto name = q.nativeLanguageName(); if (name.isEmpty()) continue; name[0] = name[0].toUpper();
        l << One{id, name, q.nativeTerritoryName(), QLocale::languageToString(q.language()) + ' ' + QLocale::territoryToString(q.territory()) + ' ' + id, ours(id.section('_', 0, 0))};
    }
    QCollator by; by.setCaseSensitivity(Qt::CaseInsensitive);
    std::stable_sort(l.begin(), l.end(), [&](const One &a, const One &b) { return a.ours != b.ours ? a.ours : !a.ours && by.compare(a.name, b.name) < 0; });
    QVariantList r; for (const auto &o : l) r << QVariantMap{{u"id"_s, o.id}, {u"name"_s, o.name}, {u"place"_s, o.place}, {u"words"_s, o.words}, {u"ours"_s, o.ours}};
    return r;
}
