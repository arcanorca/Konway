pragma Singleton
import QtQuick
import "../lib/languages.js" as Languages

// The texts of Konway in the chosen language. KDE's own i18n() cannot switch languages
// inside one window, and finds a wallpaper's texts only in the desktop's dialog, not in
// System Settings. The catalogs in ../l10n are made from po/ by tools/build_translations.sh.
QtObject {
    id: l10n

    // Code from languages.js, or "" to follow the system.
    property string language: ""
    readonly property string systemLanguage: Languages.systemLanguage(Qt.locale().uiLanguages)
    readonly property string current: resolve(language)
    readonly property bool rightToLeft: Languages.rightToLeft.indexOf(current) >= 0
    readonly property var catalog: catalogFor(current)

    readonly property var loaded: ({})

    function resolve(code) {
        return Languages.nameOf(code) ? code : systemLanguage;
    }

    function catalogFor(code) {
        if (code === "en") {
            return null;
        }
        if (loaded[code] === undefined) {
            const component = Qt.createComponent(Qt.resolvedUrl("../l10n/" + code.replace("@", "_") + ".qml"));
            loaded[code] = component.status === Component.Ready ? component.createObject(l10n) : null;
            if (!loaded[code]) {
                console.warn("Konway: no texts for " + code + ": " + component.errorString());
            }
        }
        return loaded[code];
    }

    function fill(text, values) {
        return text.replace(/%([1-9])/g, (match, n) => values[n - 1] !== undefined ? values[n - 1] : match);
    }

    function tr(text, ...values) {
        return fill((catalog && catalog.texts[text]) || text, values);
    }

    // With a note for translators, which also tells apart equal English texts.
    function trc(context, text, ...values) {
        return fill((catalog && catalog.texts[context + "\u0004" + text]) || text, values);
    }

    // For a counted thing; %1 is the count.
    function trp(one, many, count) {
        const forms = catalog && catalog.texts[one];
        return fill(forms ? forms[catalog.plural(count)] : (count === 1 ? one : many), [count]);
    }

    // For the desktop itself, which has its own configuration.
    function trIn(code, text) {
        const texts = catalogFor(resolve(code));
        return (texts && texts.texts[text]) || text;
    }
}
