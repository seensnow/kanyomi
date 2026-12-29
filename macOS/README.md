# Kanyomi for macOS — 0.1.0 beta 7

An independent native Japanese EPUB reader inspired by Hoshi Reader. SwiftUI and AppKit provide the desktop UI; Apple's WebKit renders EPUB chapters, including vertical writing and ruby. Offline Yomitan lookup uses the GPL Hoshi dictionary engine. The existing React web project is left intact.

## Beta fixes

- Reading appearance and Settings → Appearance include an opt-in **Auto-generate missing furigana** preview. Enable **Show ruby readings**, then the new switch. The macOS tokenizer generates readings locally; okurigana stays plain, publisher ruby is retained, and both writing orientations work. Chinese translations are filtered per paragraph. Names, ambiguous readings and language detection can be inaccurate; unsupported or unalignable tokens and partial markup boundaries remain unchanged. The setting persists and defaults off for existing libraries.

- Bilingual EPUB paragraphs use a consistent system fallback when the selected font lacks Han characters and that fallback covers the paragraph. This fixes uneven Chinese characters alongside Japanese text; fully covered Japanese paragraphs retain the selected font.

- The app icon and sidebar now use the Japanese kanji 「簡」, on a charcoal background with an orange glyph. The display and internal project name is Kanyomi.

- Beta 6 uses compact Hoshi-inspired glossary layouts: one collapsible heading per dictionary, numbered entries, synonyms separated by `|`, dictionary-provided name/word tags, smaller mining controls and less prominent examples. All matches still scroll continuously; original glossary indices remain available for mining.

- Beta 5 adds Settings → Appearance → Interface language (Follow system, English, 简体中文). The choice persists across launches; imported book and dictionary text keep their source language. Provider errors and some technical status messages retain their original language.
- All lookup matches now appear in one vertical scrolling document. Choose “Use for mining” on a result, or select definition text within it, to target that word for audio, saving and Anki. Selecting a result keeps the scroll position and expanded cards.

- Beta 3 brings colored dictionary source cards, part-of-speech tags, inline ruby examples and pitch graphs when available. Listen plays the configured audio source with Japanese speech fallback.

- Dictionary management stays within the window and scrolls when needed; headers, download links and import controls stay visible.
- Packaging retains only `dist/Kanyomi.app`, with a visible beta 7 version label. Distribution staging uses a temporary folder that is removed after creating the ZIP.

- Library covers use a portrait ratio and fill the card without padding or leftover background.
- Self-closing EPUB XHTML scripts are stripped before HTML rendering so they cannot swallow illustration pages. Image-only SVG/image pages fit the viewport in either writing mode.
- Dictionary and Settings include ZIP download links for Jitendex (definitions), JMnedict (names), and KANJIDIC (kanji), plus their source pages. Download a ZIP and import it without unzipping.

## Japanese–Chinese dictionaries

The Mac app bundles **中文维基词典** for offline use. The Simplified Chinese interface installs it once at the top of the dictionary list. Use Dictionary or Settings → Dictionaries to move, disable, remove or reinstall it. English users can add it from the recommendations. Coverage is partial and community-edited. The conversion keeps entries with usable readings and simplifies Chinese glosses. See [attribution and build details](THIRD_PARTY.md).

In a book, click or select text to look it up. Use the Dictionary page for manual searches. When the Chinese dictionary is first for a match, expand another source by clicking its name. The sidebar hides trailing source dates and the match count. Use the ellipsis beside the save controls to choose a mining definition when multiple definitions are available.

The [Shogakukan Japanese–Chinese dictionary](https://www.monokakido.jp/ja/dictionaries/cj3/index.html) is sold separately for Monokakido’s Dictionaries app. Kanyomi does not include that edition.

## Open the beta

Run `dist/Kanyomi.app` after packaging, or unzip `dist/Kanyomi-macOS-beta.zip`. Requires macOS 14+, built for the architecture of the build machine (this build: Apple Silicon). This development build is ad-hoc signed, without Apple notarization.

1. Import EPUBs with **⌘O**, drag and drop, or the Import button. The sample button imports the included original Japanese book and tiny test dictionary.
2. Import your Yomitan `.zip` dictionaries with **⇧⌘O**. Term, frequency, pitch, and kanji dictionaries can share a ZIP. Enable, disable, reorder, and assign definition categories in Dictionary or Settings. A tiny sample dictionary is available in `Sources/Kanyomi/Resources/SampleDictionary.zip` for testing; it is not a comprehensive Japanese dictionary.
3. Click text or hold Shift while hovering to look up a word. Select text to look up a phrase. Use the dictionary panel for definitions, pronunciation, local vocabulary saving, highlighting, and Anki mining.
4. Settings contains vertical/horizontal writing, themes, typography, custom CSS, imported fonts, audio sources, and Anki templates.
5. Open Contents for chapter navigation, full-book search, bookmarks/highlights and audiobook import/SRT matching. Arrow keys/Space page through the current chapter; ⌘[ / ⌘] change chapters; ⌘D saves a bookmark.

Data lives at `~/Library/Application Support/KanyomiMac`. Imports copy originals; deleting a library copy does not delete the source EPUB. Backup/restore includes imported EPUBs, dictionaries, vocabulary, bookmarks, statistics, fonts and settings. Google OAuth tokens and the OAuth client secret are held separately in Keychain. `KANYOMI_DATA_DIR` can isolate a test library; `SIMPLEREADER_DATA_DIR` remains supported for compatibility.

## Anki

Run Anki with AnkiConnect. Set the endpoint (default `http://127.0.0.1:8765`), deck, model and actual field names in Settings → Anki. Connect/refresh lists decks, models and fields. Each field accepts HTML and Hoshi's single-brace markers. The Lapis preset requires the matching note type installed in Anki. Audio, book covers and active audiobook cue audio are uploaded with `storeMediaFile`. Duplicate errors are shown and do not mark a note as successfully added. Local vocabulary can be exported as TSV.

## Audio

The speaker uses the configured direct audio or Yomitan JSON source. `{term}` / `{expression}` and `{reading}` are URL encoded. Local HTTP audio sources (including AnkiConnect Android sources) are supported. Audiobooks support local audio import, sequential exact matching of normalized SRT cues, playback position/rate persistence, follow-along navigation and replay. Matching reports the number of matched cues; unmatched cues still play. This beta does not yet reproduce Hoshi's fuzzy matching and sentence expansion for audio clips.

## ッツ and Google Drive

Local bookdata ZIP and progress JSON exchange works without an account. Google sync uses the `ttu-reader-data` folder and Hoshi/ッツ v1_6 bookdata, progress, statistics, cover and audioBook formats. Explicit push/pull directions prevent ambiguous overwrite decisions. Newer daily statistics win when merging. Audiobook files themselves are local; sync transfers the playback position.

Create a **Desktop app** OAuth client in the **same Google Cloud project** used by your ッツ web client. Enable Drive API, configure `drive.file`, and supply the desktop client ID/secret in Sync & Backup. Login opens the system browser with PKCE and a loopback redirect. Disable ッツ password encryption. Sync Browser DB to GDrive in ッツ before pulling; switch back to Browser DB to read. Google live sync requires your credentials and has not been verified against a real account in this build. See [Hoshi's setup guide](https://github.com/Manhhao/Hoshi-Reader/blob/main/TTUSYNC.md) and [Google's installed-app OAuth guide](https://developers.google.com/identity/protocols/oauth2/native-app).

## Build and test

No full Xcode installation or network downloads are needed; all dependency source is vendored.

```sh
./scripts/swift-build.sh test
./scripts/package-app.sh release
open dist/Kanyomi.app
```

The build script uses writable local caches and an isolated copy of the SwiftPM manifest interface. This also works around an installed Command Line Tools mismatch (old private Swift 5 interface with the newer Swift 6 library) and explicitly points C++ at the SDK's libc++ headers. It does not alter the system tools.

See `FEATURES.md` for scope, verification and remaining differences. Source and third-party licenses are included with the beta package. Hoshi Reader is not affiliated with this application.

Live beta 6 Anki check: adding a dictionary-search word through the app succeeded with the localized Basic note type and correctly mapped front/back fields. Definition content, duplicate prevention and persistence after Anki restart were verified. Select an existing deck, note type and exact field names in Settings → Anki; English defaults may differ from localized Anki names. Audio/media and book-context mining were not included in this live check.

Kanyomi uses its own storage and bundle identifiers. Existing libraries and browser settings migrate automatically; legacy identifiers are read only for upgrade compatibility. Google credentials fall back to the previous Keychain service on a user-initiated connection.

The 「簡」 logo uses the user-supplied 青柳衡山 calligraphy PNG across the native icon/sidebar and web brand/favicon. The original source pixels, transparency and proportions are preserved; rendered marks use burnt orange (#c77c5c) and center the visible ink using the new image’s ink bounds and visual center. No installed font is required.

The native app uses dark chrome with burnt-orange accents throughout navigation, controls, statistics and dictionary content. New reading preferences default to Night; the reader still supports Paper, White and Custom page themes. Web defaults to dark and uses the same orange accents in both selectable themes.

Vocabulary supports **Add word…** for manual entry, a visible delete button for each row, search and TSV export. Saved words do not track Anki note IDs or display sent-to-Anki badges. Existing vocabulary remains compatible; Anki mining and aggregate card statistics continue to work. Dictionary recommendations show compatible Yomitan downloads.

Repository: [seensnow/kanyomi](https://github.com/seensnow/kanyomi), publicly available. Native CI is required before merging into main.
