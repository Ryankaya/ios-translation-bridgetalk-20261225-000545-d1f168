import Foundation

protocol HistoryStoring {
    func load() -> [TranslationEntry]
    func save(_ entries: [TranslationEntry])
}

struct UserDefaultsHistoryStore: HistoryStoring {
    private let key = "bridgetalk.history.v1"
    private let defaults = UserDefaults.standard

    func load() -> [TranslationEntry] {
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([TranslationEntry].self, from: data)) ?? []
    }

    func save(_ entries: [TranslationEntry]) {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        defaults.set(data, forKey: key)
    }
}
