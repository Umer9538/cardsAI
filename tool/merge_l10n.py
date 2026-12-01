#!/usr/bin/env python3
"""Merge lib/l10n/parts/*.json into lib/l10n/app_{en,ur,ar}.arb.

One part per feature, each key carrying all three languages side by side:

    "scanTitle": {
      "en": "Scan", "ur": "اسکین", "ar": "مسح",
      "description": "Top bar of the scan screen",
      "placeholders": {"count": {"type": "int"}}      # optional
    }

Side by side because a translation kept in a separate file from its English
is the one that goes stale when the English changes. The merge refuses a key
missing a language, a key defined in two parts, and a translation whose
{placeholders} differ from the English — each of those ships as a wrong or
crashing string otherwise.

    python3 tool/merge_l10n.py && flutter gen-l10n
"""
import json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
PARTS = ROOT / "lib/l10n/parts"
LANGS = ("en", "ur", "ar")

merged, owner, errors = {}, {}, []
for part in sorted(PARTS.glob("*.json")):
    for key, entry in json.loads(part.read_text()).items():
        if key in owner:
            errors.append(f"{key}: in both {owner[key]} and {part.name}")
            continue
        owner[key] = part.name
        if not re.fullmatch(r"[a-z][A-Za-z0-9]*", key):
            errors.append(f"{key}: keys are lowerCamelCase")
        for lang in LANGS:
            if not entry.get(lang, "").strip():
                errors.append(f"{key}: no {lang} ({part.name})")
        def holes(text):
            return set(re.findall(r"\{(\w+)[,}]", text or ""))
        for lang in LANGS[1:]:
            if holes(entry.get(lang)) != holes(entry.get("en")):
                errors.append(f"{key}: {lang} placeholders differ from en")
        merged[key] = entry

if errors:
    print("\n".join(errors), file=sys.stderr)
    sys.exit(1)

for lang in LANGS:
    arb = {"@@locale": lang}
    for key in sorted(merged):
        entry = merged[key]
        arb[key] = entry[lang]
        if lang == "en":
            meta = {}
            if entry.get("description"):
                meta["description"] = entry["description"]
            if entry.get("placeholders"):
                meta["placeholders"] = entry["placeholders"]
            if meta:
                arb[f"@{key}"] = meta
    (ROOT / f"lib/l10n/app_{lang}.arb").write_text(
        json.dumps(arb, ensure_ascii=False, indent=2) + "\n"
    )
print(f"{len(merged)} strings in {len(list(PARTS.glob('*.json')))} parts")
