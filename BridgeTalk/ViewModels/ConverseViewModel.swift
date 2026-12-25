import Foundation
import Combine
import Translation

@MainActor
final class ConverseViewModel: ObservableObject {
    enum Phase: Equatable { case idle, translating, failed(String) }

    @Published private(set) var languages: [AppLanguage] = []
    @Published var source = AppLanguage.english { didSet { languageChanged() } }
    @Published var target = AppLanguage(identifier: "es") { didSet { languageChanged() } }
    @Published var inputText = ""
    @Published private(set) var outputText = ""
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var pairStatus: LanguageStatus = .installed
    @Published private(set) var history: [TranslationEntry]
    @Published var configuration: TranslationSession.Configuration?

    private let catalog: LanguageCatalogProviding
    private let speech: SpeechSynthesizing
    private let historyStore: HistoryStoring
    private var bag = Set<AnyCancellable>()
    private var pendingText = ""

    init(catalog: LanguageCatalogProviding, speech: SpeechSynthesizing, history: HistoryStoring) {
        self.catalog = catalog
        self.speech = speech
        self.historyStore = history
        self.history = history.load()

        $inputText
            .removeDuplicates()
            .debounce(for: .milliseconds(700), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in self?.translate() }
            .store(in: &bag)
    }

    func start() async {
        languages = await catalog.supportedLanguages()
        await refreshStatus()
    }

    func translate() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            outputText = ""; phase = .idle; return
        }
        guard source != target else {
            outputText = text; phase = .idle; return
        }
        pendingText = text
        phase = .translating
        if configuration?.source == source.language, configuration?.target == target.language {
            configuration?.invalidate()
        } else {
            configuration = .init(source: source.language, target: target.language)
        }
    }

    /// Invoked from the view's `.translationTask` closure.
    func perform(_ session: TranslationSession) async {
        let text = pendingText
        guard !text.isEmpty else { return }
        do {
            let response = try await session.translate(text)
            guard text == pendingText else { return }
            outputText = response.targetText
            phase = .idle
            record(text: text, translated: response.targetText)
            await refreshStatus()
        } catch is CancellationError {
            // superseded by a newer request
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }

    func swapLanguages() {
        let (s, t) = (source, target)
        let out = outputText
        source = t; target = s
        if !out.isEmpty { inputText = out }
    }

    func speakOutput() { if !outputText.isEmpty { speech.speak(outputText, in: target) } }

    func reuse(_ entry: TranslationEntry) {
        source = AppLanguage(identifier: entry.sourceID)
        target = AppLanguage(identifier: entry.targetID)
        inputText = entry.sourceText
    }

    func clearHistory() { history = []; historyStore.save([]) }

    private func languageChanged() {
        Task { await refreshStatus() }
        translate()
    }

    private func refreshStatus() async {
        pairStatus = await catalog.status(from: source, to: target)
    }

    private func record(text: String, translated: String) {
        guard history.first?.sourceText != text || history.first?.targetID != target.id else { return }
        let entry = TranslationEntry(id: UUID(), sourceID: source.id, targetID: target.id,
                                     sourceText: text, targetText: translated, date: .now)
        history = Array(([entry] + history).prefix(50))
        historyStore.save(history)
    }
}
