import Foundation
import Translation

@MainActor
final class PhrasebookViewModel: ObservableObject {
    @Published private(set) var languages: [AppLanguage] = []
    @Published var target = AppLanguage(identifier: "fr") { didSet { load() } }
    @Published private(set) var translations: [String: String] = [:]
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var configuration: TranslationSession.Configuration?

    let categories = PhraseCategory.all
    private var cache: [String: [String: String]] = [:]
    private let catalog: LanguageCatalogProviding
    private let speech: SpeechSynthesizing

    init(catalog: LanguageCatalogProviding, speech: SpeechSynthesizing) {
        self.catalog = catalog
        self.speech = speech
    }

    func start() async {
        languages = (await catalog.supportedLanguages()).filter { $0.id != AppLanguage.english.id }
        load()
    }

    private func load() {
        errorMessage = nil
        if let cached = cache[target.id] { translations = cached; return }
        translations = [:]
        isLoading = true
        configuration = .init(source: AppLanguage.english.language, target: target.language)
    }

    /// One batch request for every phrase; responses are matched by `clientIdentifier`.
    func perform(_ session: TranslationSession) async {
        let language = target
        let requests = categories.flatMap(\.phrases).map {
            TranslationSession.Request(sourceText: $0.english, clientIdentifier: $0.id)
        }
        do {
            var result: [String: String] = [:]
            for try await response in session.translate(batch: requests) {
                if let id = response.clientIdentifier { result[id] = response.targetText }
            }
            guard language == target else { return }
            cache[language.id] = result
            translations = result
            isLoading = false
        } catch is CancellationError {
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }

    func speak(_ phrase: Phrase) {
        if let text = translations[phrase.id] { speech.speak(text, in: target) }
    }
}
