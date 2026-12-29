Kanyomi macOS beta is GPL-3.0. The web project is separate.

- hoshidicts: https://github.com/Manhhao/hoshidicts at fcea33f98f940e45505d51049b2f855123d54f39 (GPL-3.0), including Yomitan deinflection rules and bundled dependencies. The Swift package is adapted for Swift 6.1; only the C API is exposed. Original licenses are retained under Vendor.
- ZIPFoundation 0.9.20: https://github.com/weichsel/ZIPFoundation (MIT).
- zstd: BSD/GPL dual license, supplied with hoshidicts.
- Hoshi Reader is a feature reference, not an affiliated product: https://github.com/Manhhao/Hoshi-Reader

- Logo glyph: user-supplied `簡-青柳衡山-行書-透明底 (2).png`, attributed to 青柳衡山 in the supplied filename. The original PNG is retained as Resources/BrandMark.png and public/brand-mark.png.

## JapaneseChinese.zip

This separate dictionary is adapted from [Chinese Wiktionary](https://zh.wiktionary.org/) by its contributors, extracted with [Wiktextract](https://github.com/tatuylonen/wiktextract) via Kaikki.org ([日語](https://kaikki.org/zhwiktionary/日語/index.html) and [日语](https://kaikki.org/zhwiktionary/日语/index.html), December 1, 2026 dump). For contributor histories, search the original headword or kana reading on Chinese Wiktionary and open the page history.

The dictionary and Kanyomi's changes to it are available under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). Entries were filtered by language and reading, shortened, simplified, grouped by spelling and reading, supplemented with common vocabulary and variants of 仲のいい and 仲がいい, and converted to Yomitan. Rebuild on macOS with Python 3.11 and Swift using `python3 scripts/build-chinese.py 日語.jsonl 日语.jsonl` from the macOS directory with the two downloaded exports.
