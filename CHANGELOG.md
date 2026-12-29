# Changelog

## Unreleased · macOS lookup

- Simplify the reading sidebar to one Listen button with automatic Japanese speech fallback. Keep search on the Dictionary page, remove the match-count hint, hide trailing source dates and move the mining definition picker into the save row menu.
- Bundle 93,324 spelling and reading pairs from a simplified, supplemented Chinese Wiktionary subset. Install once at first priority for the Simplified Chinese interface. Other sources initially collapse where Chinese is first. Users can reorder, disable, remove or reinstall the dictionary. Coverage is partial.
- All 32 macOS tests passed, including 仲のいい, 授業, conjugated 食べました, source order and date labels. Release packaging, ad-hoc signature verification and bundled ZIP comparison passed. Live audio providers were not tested. Version remains 0.1.0-beta.7.

## Unreleased · Library design

- Refresh the web, Mac and iPhone shelves with serif titles, a vermilion seal and landscape bindings for missing cover art. Short Han and kana titles use vertical slips. Keep EPUB contents, reading preferences and version labels unchanged.
- Use the native SwiftPM layout with full Xcode to avoid the custom compiler wrapper and resolve Testing macros. Swift 6.4 warns this backend is deprecated.
- Local validation passed on Xcode 27.3 with 30 Mac tests, Mac release packaging and an unsigned iOS Simulator build. Web lint, six tests and build passed. Checked both web themes with sample metadata and tested six widths from 320 to 1120 px in Chrome. No physical iPhone test or store submission.

## Native iPhone preview

- Add an iOS 17+ SwiftUI app with an offline EPUB bookshelf, Files import, a sample book, chapter navigation, adjustable type, horizontal and vertical reading, and saved positions.
- Share EPUB import and WebKit rendering with macOS. Add mobile viewport and padding options, organize the shared reader's layout styles, and preserve macOS layout defaults. Keep the iPhone library and preferences on-device.
- Add an unsigned iOS Simulator build to CI and document Xcode installation on a personal iPhone. The iPhone preview is source-only and covers EPUB reading. macOS remains 0.1.0-beta.7.
- Local checks: all 30 macOS tests pass, including a WebKit regression for restoring an anchor in both mobile writing modes. Xcode project references and scheme, Swift parsing, JavaScript syntax, and existing web lint, six tests and build also pass. iOS build and on-device signing require Xcode. CI and device results are tracked in the PR.

## macOS automatic furigana preview — 2026-10-16

- Add an opt-in **Auto-generate missing furigana** switch to reading appearance and Settings → Appearance. Generate Japanese readings locally with the macOS tokenizer, align readings to kanji while leaving okurigana plain, and render ruby above horizontal text or beside vertical text. Keep publisher ruby authoritative and preserve original EPUB files.
- Detect language per paragraph, including bilingual EPUBs whose root is mislabeled Japanese; skip non-Japanese text, code and SVG/math. Run generation off the UI thread and discard cancelled/stale chapter or toggle results. Hide generated and publisher readings with the existing ruby visibility control.
- Preserve base-text counts, UTF-16 offsets, selections, dictionary lookup, saved highlights and the previous CJK font fix. Existing saved preferences decode without the new optional field; automatic generation defaults off and persists when enabled.
- Validation: native tests cover system readings/okurigana, repeated-kana anchors, non-Japanese paragraphs, old settings, the real native/WebKit bridge in both writing modes, publisher ruby, emoji offsets, base-only selection, highlight regeneration and visibility toggles. All 29 native tests pass. Release packaging, strict signature verification, packaged reader-resource comparison and `git diff --check` pass. A real WebKit snapshot confirms the horizontal preview; the native bridge regression covers both orientations.
- Limits: this is a system-dictionary preview. Names, ambiguous words, language detection and segmentation can be inaccurate; tokens without a usable/aligned reading or crossing partially selected markup remain unchanged. Generated readings are not dictionary corrections or exported EPUB edits. Version remains 0.1.0-beta.7.

## macOS bilingual typography fix — 2026-10-16

- Prevent uneven Chinese glyphs in bilingual EPUB paragraphs when the selected Japanese font lacks Simplified Chinese characters. Resolve system fallback coverage per chapter/font and use one font for a text block only when it covers all of that block’s Han characters. Fully covered Japanese paragraphs retain their selected font; nested text, ruby, dimmed translations, lookup offsets and highlights remain intact.
- Validation: 26 native tests pass, including new CoreText coverage/single-font shaping and real WebKit horizontal/vertical, nested-span, nested-paragraph, font-switch and lookup-offset checks. A WebKit before/after snapshot reproduces and corrects the reported sentence. WebKit requires execution outside the process-restricted sandbox. Release packaging, strict signature verification, packaged reader-resource comparison and `git diff --check` pass.
- Limits: if no one system fallback covers a block’s Han characters, retain normal per-glyph fallback. Paragraph fallback can change line wrapping; no release/version bump is included.

## Repository rename and protection — 2026-10-09

- Rename the GitHub repository to `seensnow/kanyomi`, make it public at the owner’s request, and update the local origin URL and documentation.
- Protect main: require pull requests, current-base `web` and `macos` checks from GitHub Actions, and resolved review conversations; enforce for administrators and disable force pushes/deletion. No additional approving reviewer is required for this personal project.
- Validation: anonymous API access confirms the repository is public; GitHub reports main protected and returns the requested rules. `git diff --check` passes. Documentation-only change; previous application checks remain recorded below. No merge or release performed.

## macOS vocabulary management — 2026-10-09

- Remove the official Japanese–Chinese / Monokakido promotional block from Dictionary and Settings.
- Add a manual vocabulary form for word, reading, definition, example sentence and source, with a visible delete button on each saved word. Keep lookup saving, context-menu deletion, search and TSV export.
- Stop persisting per-word Anki note IDs and remove sent-to-Anki counts/badges. Existing saved words still load; old note IDs are discarded when saving. Anki mining remains available, and aggregate card statistics use daily activity records so vocabulary deletion does not change their count.
- Validation: 24 native tests pass, including manual vocabulary validation/persistence, deletion by identity, and decoding/re-encoding legacy Anki IDs. Release packaging and strict signature verification pass. Initial sandboxed WebKit checks failed to start helper processes; the complete suite passes outside the sandbox. Interactive form validation is unverified because UI automation resolves Kanyomi to its obsolete bundle identifier; live Anki was not repeated.

## Kanyomi naming completion — 2026-10-08

- Use Kanyomi for sample book/dictionary metadata, native data folder, bundle identifier, Google client setting and Keychain writes; use kanyomi for browser databases, preferences and folder-picker identity. Copy browser data atomically on first access and preserve the old database; move the default native library on first launch, preserve explicit data-directory overrides, and read old preferences/credentials for compatibility. Legacy identifiers remain only in upgrade and generated-package cleanup code.
- Confirmed main is unprotected. GitHub rejects branch-protection/ruleset access for this private repository with an upgrade-to-Pro-or-make-public message; visibility and account plan remain unchanged.
- Validation: web lint, six tests and production build pass; 23 native tests pass, including library migration and WebKit checks, after rerunning outside the process-restricted sandbox. Release packaging and strict signature verification pass. Existing web large-chunk warning remains. Live OAuth/credential migration and a complete existing-user upgrade have not been checked interactively.

## macOS 0.1.0-beta.7 — 2026-10-07

- Unify native and web styling around charcoal/black with burnt-orange accents, including the icon/logo, controls, dictionary examples/tags/pitch/mining selection, highlights and statistics. Native chrome is dark; sidebar navigation uses explicit buttons with a contrasting gray selected row to avoid system blue highlighting. New reading settings and the web default to dark. Keep selectable reading page themes and saved web theme choices. Validation: web lint/tests/build, native tests/release packaging, signature verification and packaged UI/icon review.

- Use the newly supplied 青柳衡山 running-script 「簡」 PNG, preserving the sage green rendering and recalculating scale/alignment from its visible ink. Keep the source PNG untouched. Use **Kanyomi** for all current display names, app bundle filename, titles and project documentation; retain the existing storage identifiers. Validation: web lint/tests/build, native tests/release packaging, signature and packaged UI/icon checks.

- Restore sage green (#4d6657) for the supplied calligraphy mark and center its visible ink by shifting it left in the native icon/sidebar and web brand/favicon. Keep the original PNG source unchanged. Validation: web lint/build, native release packaging/signature verification and visual icon/sidebar checks.

- Replace the font-based 「簡」 approximation with the user-supplied 趙孟頫 calligraphy PNG in the app icon, sidebar, web brand and favicon. Preserve the original PNG bytes and transparency, fit its proportions without stretching, and remove unused Yuji assets and attribution. Validation: matching source/asset SHA-256 hashes, web lint/build, native release packaging, signature verification and visual icon review.

- Replace the macOS app icon/sidebar mark and web brand/favicon with the requested Japanese kanji 「簡」. Use the supplied calligraphy image for the native icon and rebuild cached icons when their generator changes. Rename the display name to 「簡読み」 and internal Swift/npm targets to Kanyomi, including packaging, exports and CI artifacts. Keep legacy data directories, storage keys, bundle identifier and Keychain service so existing libraries and settings remain accessible. Add KANYOMI_DATA_DIR with the old environment variable as a fallback.
- Validation: web lint, three tests and production build pass (existing large-chunk warning); 22 native tests pass under the renamed module. The generated 512 px icon was visually checked. macOS release packaging and signature verification pass; packaged beta 7 retains the existing book, installed Jitendex/JMnedict dictionaries, Chinese interface selection and working 学 lookup.

## macOS 0.1.0-beta.6 — 2026-10-06

- Live AnkiConnect validation: the packaged app added a dictionary-search word to a dedicated test deck using localized Basic note fields. Verify term/reading, Jitendex definitions/examples/source, tags and rendered card HTML; duplicate retry is rejected with no extra note, and the note survives an Anki restart. Audio/media upload and book-context mining remain outside this live check.

- Adopt compact Hoshi-inspired dictionary typography: inline wrapping synonyms separated by `|`, smaller match/mining controls, quieter source headings and compact examples. Keep continuous vertical scrolling and ruby.
- Group each dictionary’s entries under one collapsible source heading with numbered rows. Display imported definition/term tags, including JMnedict name categories; preserve original glossary indices for mining.
- Validation: 22 native tests pass, including source grouping, tag escaping, compact synonym layout at 320 px in light/dark themes, and existing scroll/selection regression coverage. Release packaging and signature verification pass; packaged beta 6 was checked with installed Jitendex/JMnedict 学 entries, confirming inline synonyms and one source heading for all six name rows. Apple Silicon app remains ad-hoc signed, not notarized.

## macOS 0.1.0-beta.5 — 2026-10-06

- Add a persistent Follow system / English / 简体中文 interface selector in Settings → Appearance, with Chinese labels across library, reader, dictionary, settings, vocabulary, statistics and sync screens. Source book/dictionary content and provider errors retain their original language; some technical status messages remain English.
- Remove the machine-translated Japanese–Chinese dictionary download recommendation and its unused Chinese label. Document the publisher-backed Shogakukan / Monokakido option and that no publisher-authorized Yomitan ZIP has been verified. Removal validation: release packaging rebuild and signature verification; dictionary importer and lookup behavior are unchanged.
- Add the Shogakukan Japanese–Chinese official product page and Monokakido application download page to Dictionary and Settings, labeled as external paid dictionary content rather than importable ZIPs. Keep Settings dictionary management vertically scrollable with the longer link list. Validation: release package builds, signature verification and native UI checks.
- Replace left/right match paging with one continuous vertical WebKit document containing every lookup match. “Use for mining” and selecting definition text choose the corresponding result for saving, pronunciation, original-book highlighting and Anki; selection preserves scroll position and expanded cards.
- Validation: 21 native tests pass, including eight-match narrow-viewport vertical scrolling, retained scroll/card state on mining selection, language fallback, and existing EPUB/highlighting/glossary tests. Apple Silicon release app builds and is ad-hoc signed; not notarized. Packaged beta 5 was checked with the existing Jitendex が lookup: eight result sections scroll through one document, and Chinese interface labels are visible after relaunch.

## macOS 0.1.0-beta.4 — 2026-10-04

- Hide the dictionary lookup loading spinner; lookups continue without the circular indicator.

- Highlight the dictionary's matched surface text in the original EPUB, across text spans and ruby, retaining the highlight when focus moves to the dictionary. Update it when switching matches and clear it on nonmatches or manual dictionary searches.
- Use actual grapheme rectangles for pointer scanning in horizontal and vertical text. Both halves of a glyph resolve to that glyph; whitespace and ruby readings do not scan a neighboring word.
- Replace the 180 ms Shift-hover debounce with one scan per animation frame, deduplicating scans within a character. Reuse the glossary document and replace its content instead of navigating on every lookup.
- Validation: 19 native tests pass, including WebKit glyph hit tests, cross-ruby highlights, repeated hover and glossary document reuse. Local installed Jitendex queries measured 1–5 ms; full end-to-end parity with Hoshi is not claimed.

## macOS 0.1.0-beta.3 — 2026-10-04

- Present dictionary entries as collapsible source cards with colored part-of-speech tags, example sentences, highlighted keywords and pitch graphs when pitch data is installed. Frequency dictionaries appear as compact badges.
- Keep ruby and nested structured-content fragments inline instead of inserting breaks between every fragment. Match Yomitan/Hoshi `data-sc-*` selectors, including CJK data keys, so dictionary-provided styles work.
- Add a labeled Listen button and Japanese voice action; validate source audio before playback and fall back to macOS Japanese speech when loading or decoding fails.
- Support both dark and light dictionary themes and narrow reader panels.
- Validation: 17 native tests pass, including narrow WebKit glossary rendering, ruby, tags, example sections and pitch graphs in both themes. Source audio remains dependent on the configured provider and network; speech requires an installed Japanese voice.

## macOS 0.1.0-beta.2 — 2026-10-04

### Added

- Native SwiftUI/AppKit EPUB library, shelves, search, bookmarks and highlights.
- WebKit reading with vertical/horizontal text, ruby, themes, fonts and custom CSS.
- Offline Yomitan dictionaries with deinflection, frequency, pitch, kanji and glossary media.
- AnkiConnect mining, local vocabulary, reading statistics and audiobook/SRT support.
- Local backup/restore, TTU bookdata/progress exchange and optional Google Drive sync.
- Jitendex, JMnedict and KANJIDIC ZIP download links in Dictionary and Settings.

### Fixed

- Portrait library covers fill their cards without leftover background or padding.
- Self-closing XHTML scripts no longer consume illustration pages during HTML parsing.
- Image-only SVG/image pages fit the viewport in both reading orientations.
- Dictionary management scrolls within the window, keeping titles, import buttons,
  download links and navigation visible.
- Packaging leaves one app in `macOS/dist`; temporary distribution copies are removed.
  The app displays a beta 2 version label to distinguish it from older builds.

### Validation and limits

- 15 native tests pass, including real WebKit SVG resource loading in both orientations.
- Packaged Apple Silicon app builds and is ad-hoc signed. Not notarized.
- Dictionary layout and covers were checked in the running packaged app.
- Live Google Drive OAuth/sync, real Anki collections and large commercial dictionaries
  have not been verified. See `macOS/FEATURES.md` for detailed limits.

## Browser 0.1.0-beta.1 — 2026-10-04

### Added

- Local EPUB import, linked folders, IndexedDB book storage and restored reading positions.
- EPUB contents navigation, themes and reading preferences.
- Japanese Yomitan term-bank lookup and English online lookup.
- Configurable desktop AnkiConnect mining with escaped note fields and error reporting.

### Validation

- Production build and ESLint checks pass.
- Three AnkiConnect protocol tests pass.
