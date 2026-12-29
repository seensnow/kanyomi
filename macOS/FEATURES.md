# Hoshi feature comparison and beta verification

The library uses the [Kanyomi paper and ink design](../DESIGN.md) with a dark canvas, serif titles, uncropped cover art and illustrated bindings for books without covers. Reading themes remain independent.

This table covers macOS 0.1.0-beta.7. The [native iPhone preview](../iOS/README.md) shares the EPUB importer and reader renderer and has its own local library.

Reference: Hoshi Reader README plus reader, settings, sync and Sasayaki source inspected on 2026-10-04.

| Capability | macOS beta | Verification / limits |
| --- | --- | --- |
| EPUB library and shelves | Native library, copied EPUBs, covers, search, sort, named shelves, import/drop | EPUB 2 NCX + EPUB 3 navigation, nested contents and assets covered by tests |
| Vertical / horizontal, ruby | WebKit with native appearance controls; opt-in automatic missing furigana using the local macOS tokenizer | Keep publisher ruby and okurigana; filter non-Japanese paragraphs; system readings, names and language detection can be inaccurate, and unalignable or partial-markup tokens remain unchanged |
| Book navigation | Contents, full-book search, keyboard paging, progress restore | EPUB count and persisted offsets tested |
| Bookmarks and highlights | Saved location, selected passages, editable notes; transient matched-word highlight | Lookup highlights span ruby/text nodes and retain visibility without selection focus; saved highlights cannot span arbitrary nested elements |
| Popup dictionary equivalent | Docked inspector with one Listen button, no search field, match count or trailing source dates. Manual search stays on the Dictionary page. click, selection and Shift hover; compact grouped dictionary sources, numbered entries, inline synonyms and name tags; all matches scroll vertically with explicit mining selection | Hoshi engine; glyph-rectangle scanning rejects whitespace/readings, matched surface text is highlighted, and Shift scans deduplicate per glyph |
| Deinflection | Same upstream Yomitan-based engine | Ichidan and godan conjugations tested |
| Yomitan terms / frequency / pitch / kanji | ZIP import, enable/disable, order, structured glossary and images | Upstream engine supports only a subset of the full pitch metadata specification |
| Dictionary search | Offline terms/readings/kanji | Search/media tested using fixture dictionary; installed Jitendex queries measured 1–5 ms, glossary document is reused; large commercial dictionary performance not benchmarked |
| Online and local word audio | Direct URL / Yomitan JSON + macOS speech | Network/provider availability varies; live providers not guaranteed |
| Anki mining | Desktop AnkiConnect, deck/model fields, duplicate handling, local vocab TSV | Mock API coverage plus live beta 6 add/duplicate/persistence checks in a dedicated test deck; live audio/media and Lapis remain unverified |
| Hoshi/Lapis markers | All core markers listed in Settings, glossary categories, pitch SVGs, media | Marker replacement tested; selected glossary picker and kana-boundary furigana segmentation; unusual readings may use a whole-expression fallback |
| Reading statistics | Daily time/characters/lookups/cards, goal, charts, per book | Foreground + 90-second inactivity pause; forward scroll heuristic, not exact pages read |
| Japanese–Chinese dictionaries | Bundled Chinese Wiktionary subset and compatible Yomitan ZIP imports | Simplified Chinese installs the bundled dictionary first once. Lower sources initially collapse on Chinese matches. Community coverage and readings vary |
| Vocabulary | Save lookup results or manually add words, readings, definitions, examples and sources; per-row or context-menu deletion; search and TSV export | Local persistence; legacy saved words remain readable, per-word Anki IDs are discarded on save; deleting a local word does not delete an Anki note |
| Interface language | Follow system / English / 简体中文 in Settings → Appearance; persists across launches | Book and dictionary content retain their language; provider errors and some technical status messages remain untranslated |
| Themes/fonts/CSS | Paper/white/night/custom colors, system/imported fonts, custom CSS | Per-application reading appearance; paragraph-level fallback avoids mixing incompatible CJK font metrics when one system fallback covers the paragraph’s Han characters |
| ッツ sync | Bookdata ZIP, progress JSON; Google Drive push/pull, daily stats merge, cover, audio position | Local bookdata round trip tested; real OAuth/Drive integration unverified without credentials; no automatic background sync |
| Backup/restore | Full local ZIP plus recovery copy, validated restored paths | ZIP path checks tested; Keychain credentials separate |
| Sasayaki-style audiobooks | Audio + SRT, follow text, replay, rate, delay persistence, cue clip mining | SRT/UTF-16 matching tested; exact sequential normalized matching, no fuzzy sentence expansion |
| iOS sharing / AnkiMobile | Replaced with native file import and desktop AnkiConnect | Platform-specific iOS features intentionally translated for desktop |

This is an initial beta, not a claim of exact Hoshi parity. Remaining work: large-dictionary performance profiling; fuzzy audiobook matching; automatic sync with conflict handling; audio-source prioritization; cross-device live tests; notarized distributable releases.

Validation: 22 automated tests pass, including EPUB import, archive safety, dictionary deinflection/media, TTU round trip, mining markers, SRT matching and Anki API handling, including self-closing XHTML scripts and real WebKit SVG/image loading in both writing modes, plus narrow glossary rendering with inline ruby, colored tags/examples and pitch graphs in both themes. Glyph scanning, cross-ruby highlighting and glossary document reuse have WebKit regression coverage. Beta 6 additionally verifies source grouping with preserved mining indices and inline synonym layout at 320 px in both themes. Beta 5 also tests language fallback and eight matching entries in a narrow WebKit viewport, vertical overflow without horizontal overflow, and mining selection retaining scroll position and expanded-card state. Dictionary management layout and portrait covers were checked in beta 3; original-book matched highlighting and switching dictionary entries were checked in the packaged beta 4 app. Packaged beta 5 was checked in Simplified Chinese with the existing Jitendex が lookup and all eight matches in one scroll area. Packaged beta 6 was checked with installed Jitendex/JMnedict 学 entries, confirming inline synonyms and six tagged name rows under one heading. The packaged Apple Silicon app has an ad-hoc signature; it is not notarized.

Live Anki validation (beta 6): the packaged app adds a dictionary-search word through AnkiConnect v6 using localized Basic fields. Term/reading, definitions, example, source, tags and generated card HTML were verified; duplicate addition is rejected without a second note, and persistence was checked after Anki restart. Live audio/media upload, Lapis and book-context mining are not covered by this check.

Brand mark: Japanese kanji 「簡」 in the macOS icon/sidebar and web brand/favicon. Native icon generation was visually checked at 512 px; packaged beta 7 retains the existing library, dictionaries and Chinese interface settings, and 学 lookup works; the display name is 「Kanyomi」 and internal project name is Kanyomi.

Kanyomi uses its own storage and bundle identifiers. Existing libraries and browser settings migrate automatically; legacy identifiers are read only for upgrade compatibility. Google credentials fall back to the previous Keychain service on a user-initiated connection.

The 「簡」 logo uses the user-supplied 青柳衡山 calligraphy PNG across the native icon/sidebar and web brand/favicon. The original source pixels, transparency and proportions are preserved; rendered marks use burnt orange (#c77c5c) and center the visible ink using the new image’s ink bounds and visual center. No installed font is required.

The native app uses dark chrome with burnt-orange accents throughout navigation, controls, statistics and dictionary content. New reading preferences default to Night; the reader still supports Paper, White and Custom page themes. Web defaults to dark and uses the same orange accents in both selectable themes.

2026-10-09 vocabulary update: 24 native tests pass, including manual entry persistence, blank-word rejection, deletion by identity and legacy Anki ID compatibility. Release packaging and strict signature verification pass. The form has not been checked interactively because UI automation resolves the app to its obsolete bundle identifier; live Anki was not repeated.

Repository: [seensnow/kanyomi](https://github.com/seensnow/kanyomi) is public. Main requires passing browser and native CI through a pull request; force pushes and branch deletion are disabled.

2026-10-16 typography fix: 26 native tests pass, including CoreText single-font shaping and WebKit bilingual horizontal/vertical layout, nested spans/paragraphs, font switching and retained lookup offsets. Before/after WebKit snapshots reproduce and correct the reported uneven Chinese sentence. A paragraph without a complete system fallback retains per-glyph fallback; choosing a paragraph font can change line wrapping. Version remains 0.1.0-beta.7.

2026-10-16 automatic furigana preview: 29 native tests, release packaging and strict signature verification pass; the horizontal preview was checked in a WebKit snapshot. Enable Show ruby readings and Auto-generate missing furigana in reading appearance or Settings → Appearance. The optional setting defaults off and is compatible with existing libraries. Generation runs locally in the background; chapter/toggle changes cancel stale work. Base-text selections, lookup offsets, saved highlights, ruby visibility and horizontal/vertical layout have regression coverage. No book content is uploaded or written back to the imported EPUB; names and ambiguous readings still require checking. Version remains 0.1.0-beta.7.
