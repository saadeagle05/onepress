"""Builds lib/l10n/app_<lang>.arb from the pieces in lib/l10n/parts/.

Each piece is <name>.json (English, with @key notes for placeholders) plus
<name>.tr.json, <name>.ar.json, <name>.fr.json and <name>.so.json (Turkish,
Arabic, French, Somali).

Run: python3 tool/merge_arb.py && flutter gen-l10n
"""
import glob, json, os, re, sys

LANGS = ["en", "tr", "ar", "fr", "so"]
problems = []
merged = {lang: {"@@locale": lang} for lang in LANGS}
owner = {}
for path in sorted(glob.glob("lib/l10n/parts/*.json")):
    base = os.path.basename(path)[: -len(".json")]
    name, _, lang = base.partition(".")
    lang = lang or "en"
    if lang not in LANGS:
        sys.exit(f"{path}: unknown language {lang}")
    data = json.load(open(path, encoding="utf-8"))
    for k, v in data.items():
        if k == "@@locale":
            continue
        if lang != "en" and k.startswith("@"):
            continue  # notes live in the English file only
        key = (lang, k)
        if k in merged[lang] and merged[lang][k] != v:
            sys.exit(f"{k} ({lang}) is in both {owner[key]} and {path} with different text")
        merged[lang][k] = v
        owner[key] = path

en = merged["en"]
messages = [k for k in en if not k.startswith("@")]
placeholder = re.compile(r"\{([A-Za-z_]\w*)")
for lang in LANGS[1:]:
    for k in messages:
        if k not in merged[lang]:
            problems.append(f"{lang}: {k} not translated")
        elif lang != "en":
            want = set(placeholder.findall(en[k]))
            got = set(placeholder.findall(merged[lang][k]))
            if want - got:
                problems.append(f"{lang}: {k} is missing {sorted(want - got)}")
    for k in list(merged[lang]):
        if not k.startswith("@") and k not in en:
            problems.append(f"{lang}: {k} has no English text")
            del merged[lang][k]

for lang in LANGS:
    json.dump(merged[lang], open(f"lib/l10n/app_{lang}.arb", "w", encoding="utf-8"),
              ensure_ascii=False, indent=2)
print(f"{len(messages)} messages")
for p in problems:
    print("  " + p)
