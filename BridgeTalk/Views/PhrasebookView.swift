import SwiftUI
import Translation

struct PhrasebookView: View {
    @StateObject var viewModel: PhrasebookViewModel

    init(viewModel: @autoclosure @escaping () -> PhrasebookViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LanguageMenu(title: "Translate English into", selection: $viewModel.target,
                                 languages: viewModel.languages)
                        .listRowInsets(EdgeInsets())
                    if let error = viewModel.errorMessage {
                        Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.red)
                    }
                    if viewModel.isLoading {
                        HStack { ProgressView(); Text("Translating phrasebook…").foregroundStyle(.secondary) }
                    }
                }
                ForEach(viewModel.categories) { category in
                    Section(category.title) {
                        ForEach(category.phrases) { phrase in
                            PhraseRow(phrase: phrase, translated: viewModel.translations[phrase.id]) {
                                viewModel.speak(phrase)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Phrasebook")
        }
        .task { await viewModel.start() }
        .translationTask(viewModel.configuration) { session in
            await viewModel.perform(session)
        }
    }
}

private struct PhraseRow: View {
    let phrase: Phrase
    let translated: String?
    let speak: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(phrase.english).font(.subheadline).foregroundStyle(.secondary)
                Text(translated ?? "…").font(.body.weight(.medium))
            }
            Spacer()
            Button(action: speak) { Image(systemName: "speaker.wave.2.fill") }
                .buttonStyle(.borderless).disabled(translated == nil)
                .accessibilityLabel("Speak translation")
        }
    }
}
