#!/usr/bin/env bash
# Collects the settings texts into po/konway.pot, updates po/*.po and compiles them into
# contents/locale. Needs gettext. To add a language, copy po/konway.pot to po/<code>.po.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${repo_root}"
domain="plasma_wallpaper_com.github.arcanorca.konway"

xgettext --from-code=UTF-8 --language=JavaScript --no-wrap --sort-by-file --no-location \
  --add-comments=i18n --package-name=Konway \
  -ki18nd:2 -ki18ndc:2c,3 -ki18ndp:2,3 -ki18ndcp:2c,3,4 \
  -o po/konway.pot contents/ui/*.qml contents/ui/components/*.qml
sed -i '/^"POT-Creation-Date:/d; s/charset=CHARSET/charset=UTF-8/' po/konway.pot

for po in po/*.po; do
  lang="$(basename "${po}" .po)"
  out="contents/locale/${lang}/LC_MESSAGES"
  mkdir -p "${out}"
  msgmerge --quiet --update --backup=none --no-wrap --no-fuzzy-matching "${po}" po/konway.pot
  echo -n "${lang}: "
  msgfmt --check-format --check-header --statistics -o "${out}/${domain}.mo" "${po}"
done
