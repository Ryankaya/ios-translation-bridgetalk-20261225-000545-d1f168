import Foundation
import Translation

@MainActor
final class LanguagesViewModel: ObservableObject {
    @Published private(set) var languages: [AppLanguage] = []
    @Published private(set) var statuses: [String: LanguageStatus] = [:]
    @Published private(set) var downloading: String?
    @Published private(set) var errorMessage: String?
    @Published var configuration: TranslationSession.Configuration?

    private let catalog: LanguageCatalogProviding
    private var pending: AppLanguage?

    init(catalog: LanguageCatalogProviding) { self.catalog = catalog }

    var installedCount: Int { statuses.values.filter { $0 == .installed }.count }

    func start() async {
        languages = (await catalog.supportedLanguages()).filter { $0.id != AppLanguage.english.id }
        await refresh()
    }

    func refresh() async {
        var map: [String: LanguageStatus] = [:]
        for language in languages {
            map[language.id] = await catalog.status(from: .english, to: language)
        }
        statuses = map
    }

    func download(_ language: AppLanguage) {
        errorMessage = nil
        pending = language
        downloading = language.id
        configuration = .init(source: AppLanguage.english.language, target: language.language)
    }

    func perform(_ session: TranslationSession) async {
        do {
            try await session.prepareTranslation()
        } catch is CancellationError {
        } catch {
            errorMessage = error.localizedDescription
        }
        downloading = nil
        pending = nil
        await refresh()
    }
}
