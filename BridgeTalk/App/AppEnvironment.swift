import Foundation

/// Composition root: owns the long-lived services and builds view models.
struct AppEnvironment {
    let catalog: LanguageCatalogProviding
    let speech: SpeechSynthesizing
    let history: HistoryStoring

    static let live = AppEnvironment(
        catalog: LanguageCatalog(),
        speech: SpeechService(),
        history: UserDefaultsHistoryStore()
    )

    @MainActor func makeConverseViewModel() -> ConverseViewModel {
        ConverseViewModel(catalog: catalog, speech: speech, history: history)
    }
    @MainActor func makePhrasebookViewModel() -> PhrasebookViewModel {
        PhrasebookViewModel(catalog: catalog, speech: speech)
    }
    @MainActor func makeLanguagesViewModel() -> LanguagesViewModel {
        LanguagesViewModel(catalog: catalog)
    }
}
