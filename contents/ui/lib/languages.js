.pragma library

// Every language Plasma itself is translated into, as its Region & Language page lists
// them (Plasma 6.6), under its own name. Codes are KDE's.
var list = [
    ["id", "Bahasa Indonesia"], ["ast", "Asturianu"], ["az", "Azərbaycan"], ["bs", "Bosanski"], ["ca", "Català"],
    ["ca@valencia", "Català (valencià)"], ["cs", "Čeština"], ["da", "Dansk"], ["de", "Deutsch"], ["et", "Eesti"],
    ["en", "English"], ["en_GB", "English (UK)"], ["es", "Español"], ["eo", "Esperanto"], ["eu", "Euskara"],
    ["fr", "Français"], ["ga", "Gaeilge"], ["gl", "Galego"], ["ia", "Interlingua"], ["ie", "Interlingue"],
    ["is", "Íslenska"], ["it", "Italiano"], ["lv", "Latviešu"], ["lt", "Lietuvių"], ["hu", "Magyar"],
    ["nl", "Nederlands"], ["nb", "Norsk bokmål"], ["nn", "Norsk nynorsk"], ["nds", "Plattdüütsch"],
    ["pl", "Polski"], ["pt", "Português"], ["pt_BR", "Português (Brasil)"], ["ro", "Română"], ["sq", "Shqip"],
    ["sk", "Slovenčina"], ["sl", "Slovenščina"], ["sr@latin", "Srpski (ekavica)"],
    ["sr@ijekavianlatin", "Srpski (ijekavica)"], ["fi", "Suomi"], ["sv", "Svenska"], ["vi", "Tiếng Việt"],
    ["tok", "Toki Pona"], ["tr", "Türkçe"], ["el", "Ελληνικά"], ["be", "Беларуская"], ["bg", "Български"],
    ["ru", "Русский"], ["sr", "Српски (екавица)"], ["sr@ijekavian", "Српски (ијекавица)"], ["tg", "Тоҷикӣ"],
    ["uk", "Українська"], ["ka", "ქართული"], ["he", "עברית"], ["ar", "العربية"], ["fa", "فارسی"],
    ["sa", "संस्कृतम्"], ["hi", "हिन्दी"], ["pa", "ਪੰਜਾਬੀ"], ["ta", "தமிழ்"], ["ml", "മലയാളം"], ["th", "ไทย"],
    ["ko", "한국어"], ["ja", "日本語"], ["zh_CN", "简体中文"], ["zh_TW", "繁體中文"]
].map(function (entry) { return { code: entry[0], name: entry[1] }; });

var rightToLeft = ["ar", "fa", "he"];

function nameOf(code) {
    const found = list.filter(function (entry) { return entry.code === code; });
    return found.length > 0 ? found[0].name : "";
}

// Our code for one language tag such as "pt-Latn-BR", "sr-latin" or "ca-valencia", or "".
function codeFor(tag) {
    const parts = String(tag).toLowerCase().split(/[-_@]/);
    const has = function (part) { return parts.indexOf(part) > 0; };
    let code = parts[0];
    if (code === "zh") {
        code = has("hant") || (!has("hans") && (has("tw") || has("hk") || has("mo"))) ? "zh_TW" : "zh_CN";
    } else if (code === "pt" && has("br")) {
        code = "pt_BR";
    } else if (code === "en" && has("gb")) {
        code = "en_GB";
    } else if (code === "ca" && has("valencia")) {
        code = "ca@valencia";
    } else if (code === "no") {
        code = "nb";
    } else if (code === "sr") {
        const latin = has("latin") || has("latn") || has("ijekavianlatin");
        const ijekavian = has("ijekavian") || has("ijekavianlatin");
        code = ijekavian ? (latin ? "sr@ijekavianlatin" : "sr@ijekavian") : (latin ? "sr@latin" : "sr");
    }
    return nameOf(code) ? code : "";
}

// The first language of the system's own order of preference that Konway speaks.
function systemLanguage(tags) {
    for (let i = 0; i < (tags || []).length; ++i) {
        const code = codeFor(tags[i]);
        if (code) {
            return code;
        }
    }
    return "en";
}
