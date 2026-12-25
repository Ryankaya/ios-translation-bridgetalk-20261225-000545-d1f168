import Foundation
import Translation

protocol LanguageCatalogProviding: Sendable {
    func supportedLanguages() async -> [AppLanguage]
    func status(from source: AppLanguage, to target: AppLanguage) async -> LanguageStatus
}

/// Wraps `LanguageAvailability` and caches the supported-language list.
actor LanguageCatalog: LanguageCatalogProviding {
    private let availability = LanguageAvailability()
    private var cache: [AppLanguage]?

    func supportedLanguages() async -> [AppLanguage] {
        if let cache { return cache }
        let languages = await availability.supportedLanguages
        var seen = Set<String>()
        let result = languages.map(AppLanguage.init(language:))
            .filter { seen.insert($0.id).inserted }
            .sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
        cache = result
        return result
    }

    func status(from source: AppLanguage, to target: AppLanguage) async -> LanguageStatus {
        switch await availability.status(from: source.language, to: target.language) {
        case .installed: .installed
        case .supported: .downloadable
        case .unsupported: .unsupported
        @unknown default: .unsupported
        }
    }
}
