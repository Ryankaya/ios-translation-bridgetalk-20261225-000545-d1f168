import Foundation

struct Phrase: Identifiable, Hashable {
    let id: String
    let english: String
}

struct PhraseCategory: Identifiable, Hashable {
    let id: String
    let title: String
    let symbol: String
    let phrases: [Phrase]

    static let all: [PhraseCategory] = [
        make("greetings", "Greetings", "hand.wave", [
            "Hello, nice to meet you.", "Good morning!", "Thank you very much.",
            "Excuse me, do you speak English?", "I don't understand."]),
        make("transit", "Getting Around", "tram.fill", [
            "Where is the nearest train station?", "How much is a ticket to the airport?",
            "Please take me to this address.", "Which platform does this train leave from?",
            "Can you show me on the map?"]),
        make("food", "Food & Drink", "fork.knife", [
            "A table for two, please.", "I am allergic to peanuts.",
            "What do you recommend?", "The bill, please.", "Is this vegetarian?"]),
        make("emergency", "Emergency", "cross.case.fill", [
            "I need a doctor.", "Please call the police.", "I lost my passport.",
            "Where is the nearest pharmacy?", "This is an emergency."]),
        make("stay", "Lodging", "bed.double.fill", [
            "I have a reservation under this name.", "Is breakfast included?",
            "What is the Wi-Fi password?", "Could I have an extra towel?",
            "What time is check-out?"])
    ]

    private static func make(_ id: String, _ title: String, _ symbol: String, _ texts: [String]) -> PhraseCategory {
        PhraseCategory(id: id, title: title, symbol: symbol,
                       phrases: texts.enumerated().map { Phrase(id: "\(id)-\($0.offset)", english: $0.element) })
    }
}
