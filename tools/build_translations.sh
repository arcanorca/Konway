#!/usr/bin/env bash
# Collects the texts of Konway into po/konway.pot, updates po/*.po and turns them into the
# catalogs in contents/ui/l10n. Needs gettext and python3. To add a language, copy
# po/konway.pot to po/<code>.po and list the code in contents/ui/lib/languages.js.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${repo_root}"

xgettext --from-code=UTF-8 --language=JavaScript --no-wrap --sort-by-file --no-location \
  --add-comments=i18n --package-name=Konway \
  -k -ktr:1 -ktrIn:2 -ktrc:1c,2 -ktrp:1,2 \
  -o po/konway.pot contents/ui/*.qml contents/ui/components/*.qml po/metadata.js
# %1 and %1% are ours, not a JavaScript format; tests/libraries.test.js checks them.
sed -i '/^#, javascript-format$/d; /^"POT-Creation-Date:/d; s/charset=CHARSET/charset=UTF-8/' po/konway.pot

for po in po/*.po; do
  msgmerge --quiet --update --backup=none --no-wrap --no-fuzzy-matching "${po}" po/konway.pot
  echo -n "$(basename "${po}" .po): "
  msgfmt --statistics -o /dev/null "${po}"
done
python3 tools/build_catalogs.py
