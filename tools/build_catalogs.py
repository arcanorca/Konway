#!/usr/bin/env python3
"""Turns po/*.po into the catalogs Konway loads, contents/ui/l10n/<code>.qml, and puts the
translated description into metadata.json. Called by build_translations.sh."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "contents/ui/l10n"
DESCRIPTION = "description of the wallpaper"


def read_po(path):
    """The header text and the entries, each a dict of its po keywords."""
    entries, entry, key = [], None, None
    for line in path.read_text(encoding="utf-8").splitlines():
        match = re.match(r'(msgctxt|msgid_plural|msgid|msgstr(?:\[\d\])?) (".*")$', line)
        if match:
            if match[1] == "msgctxt" or (match[1] == "msgid" and key != "msgctxt"):
                entry = {}
                entries.append(entry)
            key = match[1]
            entry[key] = json.loads(match[2])
        elif line.startswith('"'):
            entry[key] += json.loads(line)
    return entries[0]["msgstr"], entries[1:]


def catalog(header, entries):
    texts = {}
    for entry in entries:
        key = entry["msgid"]
        if "msgctxt" in entry:
            key = entry["msgctxt"] + "\u0004" + key
        if "msgid_plural" in entry:
            forms = [entry[k] for k in sorted(entry) if k.startswith("msgstr[")]
            if all(forms):
                texts[key] = forms
        elif entry["msgstr"] and entry.get("msgctxt") != DESCRIPTION:
            texts[key] = entry["msgstr"]
    plural = re.search(r"plural=([-+*/%<>=!&|?:() n\d]+);", header)[1].strip()
    # JSON, except that the separator stays readable as an escape.
    body = json.dumps(texts, ensure_ascii=False, indent=8)[:-1].rstrip() + "\n    })"
    return (
        "// Made from po/ by tools/build_translations.sh. Edit the .po file instead.\n"
        "import QtQml\n\nQtObject {\n"
        f"    function plural(n) {{ return Number({plural}); }}\n"
        f"    readonly property var texts: ({body}\n}}\n"
    )


def main():
    OUT.mkdir(exist_ok=True)
    for old in OUT.glob("*.qml"):
        old.unlink()
    descriptions = {}
    for po in sorted((ROOT / "po").glob("*.po")):
        header, entries = read_po(po)
        (OUT / (po.stem.replace("@", "_") + ".qml")).write_text(catalog(header, entries), encoding="utf-8")
        for entry in entries:
            if entry.get("msgctxt") == DESCRIPTION and entry["msgstr"] and po.stem != "en_GB":
                descriptions[f"Description[{po.stem}]"] = entry["msgstr"]

    path = ROOT / "metadata.json"
    metadata = json.loads(path.read_text(encoding="utf-8"))
    plugin = {}
    for key, value in metadata["KPlugin"].items():
        if key.startswith("Description["):
            continue
        plugin[key] = value
        if key == "Description":
            plugin.update(descriptions)
    metadata["KPlugin"] = plugin
    path.write_text(json.dumps(metadata, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
