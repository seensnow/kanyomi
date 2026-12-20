# Kanyomi for iPhone

The first native preview requires iOS 17 or later. Import EPUBs from Files or open the included sample. Read horizontally or vertically, change text size, jump through the table of contents, and resume where you left off. Imported books work offline.

## Install on your iPhone

1. Install [Xcode](https://apps.apple.com/app/xcode/id497799835) on your Mac, then open `iOS/Kanyomi.xcodeproj`.
2. Sign in under Xcode → Settings → Apple Accounts. In the Kanyomi target's Signing & Capabilities tab, select your team and keep automatic signing enabled. If the bundle identifier is unavailable, change it to a unique value.
3. Connect and unlock your iPhone. Follow Apple's device trust prompts. If Xcode asks for Developer Mode, enable it in Settings → Privacy & Security on the iPhone and confirm after restarting.
4. Select your iPhone as the run destination and choose Run (⌘R). Xcode builds, signs, and installs Kanyomi. Free Personal Team signing expires after seven days and requires running from Xcode again.

This preview is distributed as source. An App Store or TestFlight install requires a separately signed and published build. [Apple's device installation guide](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) · [Personal Team limits](https://developer.apple.com/help/account/basics/about-your-developer-account/)

## Code and storage

| File | Responsibility |
| --- | --- |
| `Sources/KanyomiApp.swift` | SwiftUI bookshelf, Files picker and sample |
| `Sources/LibraryStore.swift` | Import, removal and app-private storage |
| `Sources/ReadingView.swift` | Chapter navigation and reading settings |
| `Sources/MobileChapterView.swift` | Local WebKit page and messages from the shared reader script |

The Xcode target uses the existing EPUB importer, models, reader JavaScript and vendored ZIPFoundation from `macOS/`. Each imported book has a copy of its EPUB and extracted content under the iOS app's Application Support directory. The bookshelf is a JSON file, and small reading positions and layout preferences use UserDefaults. The phone library is independent of the Mac library.

The preview covers local EPUB reading. Desktop dictionary ZIPs, app-provided translation, audiobook controls, Anki, and Drive sync are outside this preview.

## Simulator build

```sh
xcodebuild -project iOS/Kanyomi.xcodeproj -scheme Kanyomi \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```
