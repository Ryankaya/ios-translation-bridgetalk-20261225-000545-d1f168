# BridgeTalk — Apple Translation framework demo

An on-device travel interpreter built with SwiftUI and the **Translation** framework (iOS 18+). All translation runs locally once language packs are installed.

## Features
- **Converse** – live, debounced translation as you type, language swap, speech output (`AVSpeechSynthesizer`), share/copy, persisted history. Uses `.translationTask` + `TranslationSession.translate(_:)`.
- **Phrasebook** – a curated travel phrasebook translated in a single batch with `TranslationSession.translate(batch:)`, matched back via `clientIdentifier`, cached per language.
- **Languages** – browse supported languages with `LanguageAvailability`, see installed vs downloadable packs, and pre-download with `prepareTranslation()`.

## Architecture (MVVM)
- `Models/` – `AppLanguage`, `Phrase`, `TranslationEntry`
- `Services/` – `LanguageCatalog` (protocol + actor), `SpeechService`, `HistoryStore` (protocol-based, injectable)
- `ViewModels/` – `ConverseViewModel`, `PhrasebookViewModel`, `LanguagesViewModel` (own `TranslationSession.Configuration`; views only forward the session)
- `Views/` – SwiftUI views; `App/AppEnvironment` is the composition root

## Build
```bash
xcodegen generate
open BridgeTalk.xcodeproj
```
Requires Xcode 16+ and iOS 18+. Translation sessions need a real device or a simulator able to download language packs.

## Apple documentation
- https://developer.apple.com/documentation/translation
- https://developer.apple.com/documentation/translation/translationsession
- https://developer.apple.com/documentation/translation/languageavailability
- https://developer.apple.com/documentation/avfoundation/avspeechsynthesizer
