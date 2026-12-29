"""Convert Kaikki's Chinese Wiktionary 日語 and 日语 JSONL exports to Yomitan.

Run on macOS: python3 scripts/build-chinese.py 日語.jsonl 日语.jsonl
See THIRD_PARTY.md for the source snapshot and attribution.
"""
import json
from pathlib import Path
import re
import subprocess
import sys
import zipfile

TITLE = "中文维基词典"
OUTPUT = Path(__file__).resolve().parents[1] / "Sources/Kanyomi/Resources/JapaneseChinese.zip"
KANA = re.compile("[ぁ-ゖァ-ヺー]+")
HAN = re.compile("[一-鿿]")


def reading(word, forms):
    if KANA.fullmatch(word):
        return word
    for form in forms:
        if "canonical" not in form.get("tags", []) or form["form"] not in (word, word + "する"):
            continue
        rest, result = word, ""
        for base, kana in form.get("ruby", []):
            before, sep, rest = rest.partition(base)
            if not sep:
                break
            result += before + kana
        else:
            if KANA.fullmatch(result + rest):
                return result + rest


def inline_definition(word, gloss):
    # Some older pages embed the reading, part of speech and examples in one sense.
    heading, _, body = gloss.partition("\n")
    kana = heading.removeprefix(word + "【").removesuffix("】")
    if not heading.startswith(word + "【") or not KANA.fullmatch(kana):
        return None
    label = re.match(r"^[名自他五上一下形動动副助接尾頭头連连体代感サカトスル·•・]+(?=\s)", body)
    text = body[label.end():].strip() if label else body.strip()
    meaning = re.sub(r"^1[.．]\s*", "", text.split("\n")[0])
    if not HAN.search(meaning):
        return None
    pos = label.group() if label else ""
    rule = ("v5" if "五" in pos else "v1" if "一" in pos else "vs" if "サ" in pos
            else "adj-i" if pos == "形" and word.endswith("い") else "")
    return kana, rule, meaning


def rules(entry):
    if entry["pos"] == "adj" and entry["word"].endswith("い"):
        return "adj-i"
    if entry["pos"] != "verb":
        return ""
    word = entry["word"]
    if any(f["form"] == word + "する" for f in entry.get("forms", [])):
        return "vs"
    if word.endswith("する"):
        return "vs"
    if word in ("来る", "くる"):
        return "vk"
    for form in entry.get("forms", []):
        if "continuative" in form.get("tags", []):
            return "v1" if word.endswith("る") and form["form"] == word[:-1] else "v5"
    return ""


def simplified(lines):
    # Convert Chinese glosses only. Keep Japanese spellings and readings intact.
    code = """
    import Foundation
    while let line = readLine() {
        print(line.applyingTransform(StringTransform("Traditional-Simplified"), reverse: false) ?? line)
    }
    """
    return subprocess.run(["swift", "-module-cache-path", str(Path(__file__).resolve().parents[1] / ".build/tooling/swift"), "-e", code], input="\n".join(lines) + "\n",
                          text=True, stdout=subprocess.PIPE, check=True).stdout.split("\n")[:-1]


def build(paths):
    entries = {}
    for path in paths:
        with open(path, encoding="utf8") as source:
            for line in source:
                item = json.loads(line)
                word, forms = item["word"], item.get("forms", [])
                if item["lang_code"] != "ja" or item["pos"] in ("character", "romanization"):
                    continue
                kana = reading(word, forms)
                glosses = []
                for sense in item.get("senses", []):
                    for gloss in sense.get("glosses", []):
                        if gloss.startswith(word + "【"):
                            if inline := inline_definition(word, gloss):
                                sound, rule, meaning = inline
                                tags, meanings = entries.setdefault((word, sound), (set(), []))
                                if rule:
                                    tags.add(rule)
                                meanings.append(meaning)
                            continue
                        gloss = gloss.split("\n")[0].strip()
                        if HAN.search(gloss) and not re.search("詞條尚未|词条尚未|^〈[^〉]+〉$", gloss):
                            glosses.append(gloss)
                if not kana or not glosses:
                    continue
                spellings = [word]
                if word == kana:
                    spellings += [f["form"] for f in forms if {"alternative", "kanji"} <= set(f.get("tags", []))]
                for spelling in spellings:
                    key = (spelling, kana)
                    tags, meanings = entries.setdefault(key, (set(), []))
                    if rule := rules(item):
                        tags.add(rule)
                    meanings.extend(glosses)

    # Fill common gaps caused by redirects or missing reading markup.
    for word, kana, meaning in [
        ("本", "ほん", "书，书籍；也用于计数细长的物品。"),
        ("猫", "ねこ", "猫。"), ("犬", "いぬ", "狗。"),
        ("花", "はな", "花，花朵。"), ("水", "みず", "水；凉水。"),
        ("こんにちは", "こんにちは", "你好，日安。"),
        ("仲", "なか", "人与人之间的关系，交情。"),
        ("空腹", "くうふく", "肚子饿，空腹。"),
        ("乗り切る", "のりきる", "渡过难关，挺过去。"),
    ]:
        entries.setdefault((word, kana), ({"v5"} if word == "乗り切る" else set(), [meaning]))

    # Supplement common relationship expressions and their spelling variants.
    for particle in ("の", "が"):
        for adjective, kana in (("いい", "いい"), ("良い", "よい"), ("良い", "いい"), ("よい", "よい")):
            entries[("仲" + particle + adjective, "なか" + particle + kana)] = (
                set(), ["关系好，感情亲密。"])
    unique = list(dict.fromkeys(g for _, meanings in entries.values() for g in meanings))
    # Preserve bracketed Japanese spelling labels within Chinese glosses.
    labels = re.compile("【[^】]*】")
    converted = simplified([labels.sub("【】", g) for g in unique])
    assert len(unique) == len(converted)
    translations = {}
    for gloss, text in zip(unique, converted):
        original = iter(labels.findall(gloss))
        translations[gloss] = labels.sub(lambda _: next(original), text)
    rows = []
    for (word, kana), (tags, meanings) in entries.items():
        glosses = list(dict.fromkeys(translations[g] for g in meanings))
        rows.append([word, kana if kana != word else "", "", " ".join(sorted(tags)), 0, glosses, -1, ""])
    return rows


def write(rows):
    def add(name, value):
        info = zipfile.ZipInfo(name)
        archive.writestr(info, json.dumps(value, ensure_ascii=False, separators=(",", ":")), zipfile.ZIP_DEFLATED)

    with zipfile.ZipFile(OUTPUT, "w") as archive:
        add("index.json", {"title": TITLE, "format": 3, "revision": "2026-12-01",
                           "author": "Chinese Wiktionary contributors via Kaikki.org and Kanyomi contributors",
                           "url": "https://zh.wiktionary.org/",
                           "description": "Selected, simplified and supplemented Japanese entries. CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0/"})
        for offset in range(0, len(rows), 5000):
            add(f"term_bank_{1 + offset // 5000}.json", rows[offset:offset + 5000])
    print(len(rows), "entries")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    write(build(sys.argv[1:]))
