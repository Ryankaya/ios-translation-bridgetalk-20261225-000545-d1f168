import Foundation

/// A translation language, wrapping `Locale.Language` with display helpers.
struct AppLanguage: Identifiable, Hashable {
    let language: Locale.Language

    var id: String { language.minimalIdentifier }
    var displayName: String {
        Locale.current.localizedString(forIdentifier: id) ?? id
    }
    var nativeName: String {
        Locale(identifier: id).localizedString(forIdentifier: id) ?? displayName
    }
    /// BCP-47 tag with a region when one can be inferred, for speech voices.
    var speechTag: String {
        let maximal = Locale.Language(identifier: id).maximalIdentifier.split(separator: "-")
        let code = language.languageCode?.identifier ?? id
        if let region = maximal.last, region.count == 2 || region.count == 3, region != Substring(code) {
            return "\(code)-\(region)"
        }
        return code
    }

    init(language: Locale.Language) { self.language = language }
    init(identifier: String) { self.language = Locale.Language(identifier: identifier) }

    static let english = AppLanguage(identifier: "en")
}

enum LanguageStatus: Equatable {
    case installed, downloadable, unsupported

    var label: String {
        switch self {
        case .installed: "On device"
        case .downloadable: "Download needed"
        case .unsupported: "Unsupported"
        }
    }
    var symbol: String {
        switch self {
        case .installed: "checkmark.circle.fill"
        case .downloadable: "arrow.down.circle"
        case .unsupported: "xmark.octagon"
        }
    }
}
