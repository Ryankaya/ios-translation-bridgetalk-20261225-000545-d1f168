import Foundation

struct TranslationEntry: Identifiable, Codable, Hashable {
    let id: UUID
    let sourceID: String
    let targetID: String
    let sourceText: String
    let targetText: String
    let date: Date
}
