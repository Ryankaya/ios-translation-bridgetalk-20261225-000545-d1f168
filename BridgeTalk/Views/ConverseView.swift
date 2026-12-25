import SwiftUI
import Translation

struct ConverseView: View {
    @StateObject var viewModel: ConverseViewModel

    init(viewModel: @autoclosure @escaping () -> ConverseViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    languageBar
                    inputCard
                    outputCard
                    historySection
                }
                .padding()
            }
            .navigationTitle("BridgeTalk")
            .background(Color(.systemGroupedBackground))
        }
        .task { await viewModel.start() }
        .translationTask(viewModel.configuration) { session in
            await viewModel.perform(session)
        }
    }

    private var languageBar: some View {
        HStack {
            LanguageMenu(title: "From", selection: $viewModel.source, languages: viewModel.languages)
            Button { viewModel.swapLanguages() } label: {
                Image(systemName: "arrow.left.arrow.right.circle.fill").font(.title)
            }
            .accessibilityLabel("Swap languages")
            LanguageMenu(title: "To", selection: $viewModel.target, languages: viewModel.languages)
        }
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextEditor(text: $viewModel.inputText)
                .frame(minHeight: 110)
                .scrollContentBackground(.hidden)
                .overlay(alignment: .topLeading) {
                    if viewModel.inputText.isEmpty {
                        Text("Type something to translate…").foregroundStyle(.tertiary)
                            .padding(.top, 8).padding(.leading, 5).allowsHitTesting(false)
                    }
                }
            HStack {
                Label(viewModel.pairStatus.label, systemImage: viewModel.pairStatus.symbol)
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                if !viewModel.inputText.isEmpty {
                    Button("Clear") { viewModel.inputText = "" }.font(.caption)
                }
            }
        }
        .card()
    }

    private var outputCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            switch viewModel.phase {
            case .translating:
                HStack { ProgressView(); Text("Translating…").foregroundStyle(.secondary) }
            case .failed(let message):
                Label(message, systemImage: "exclamationmark.triangle").foregroundStyle(.red).font(.callout)
            case .idle:
                if viewModel.outputText.isEmpty {
                    Text("Translation appears here").foregroundStyle(.tertiary)
                } else {
                    Text(viewModel.outputText).font(.title3).textSelection(.enabled)
                }
            }
            if !viewModel.outputText.isEmpty {
                HStack(spacing: 20) {
                    Button { viewModel.speakOutput() } label: { Label("Speak", systemImage: "speaker.wave.2.fill") }
                    ShareLink(item: viewModel.outputText) { Label("Share", systemImage: "square.and.arrow.up") }
                    Button { UIPasteboard.general.string = viewModel.outputText } label: { Label("Copy", systemImage: "doc.on.doc") }
                }
                .font(.subheadline).labelStyle(.iconOnly)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 90, alignment: .leading)
        .card()
    }

    @ViewBuilder private var historySection: some View {
        if !viewModel.history.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Recent").font(.headline)
                    Spacer()
                    Button("Clear", role: .destructive) { viewModel.clearHistory() }.font(.caption)
                }
                ForEach(viewModel.history.prefix(8)) { entry in
                    Button { viewModel.reuse(entry) } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.sourceText).foregroundStyle(.primary).lineLimit(1)
                            Text(entry.targetText).foregroundStyle(.secondary).font(.subheadline).lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Divider()
                }
            }
            .card()
        }
    }
}

struct LanguageMenu: View {
    let title: String
    @Binding var selection: AppLanguage
    let languages: [AppLanguage]

    var body: some View {
        Menu {
            Picker(title, selection: $selection) {
                ForEach(languages) { Text($0.displayName).tag($0) }
            }
        } label: {
            VStack(spacing: 2) {
                Text(title).font(.caption2).foregroundStyle(.secondary)
                Text(selection.displayName).font(.headline).lineLimit(1)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(.background, in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

extension View {
    func card() -> some View {
        padding().background(.background, in: RoundedRectangle(cornerRadius: 16))
    }
}
