import SwiftUI
import Translation

struct LanguagesView: View {
    @StateObject var viewModel: LanguagesViewModel

    init(viewModel: @autoclosure @escaping () -> LanguagesViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("\(viewModel.installedCount) of \(viewModel.languages.count) languages ready offline")
                    if let error = viewModel.errorMessage {
                        Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.red)
                    }
                } footer: {
                    Text("Language packs are downloaded once and translate fully on device.")
                }
                Section("Languages") {
                    ForEach(viewModel.languages) { language in
                        let status = viewModel.statuses[language.id] ?? .unsupported
                        HStack {
                            VStack(alignment: .leading) {
                                Text(language.displayName)
                                Text(language.nativeName).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if viewModel.downloading == language.id {
                                ProgressView()
                            } else if status == .downloadable {
                                Button("Get") { viewModel.download(language) }.buttonStyle(.bordered)
                            } else {
                                Image(systemName: status.symbol)
                                    .foregroundStyle(status == .installed ? .green : .secondary)
                                    .accessibilityLabel(status.label)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Languages")
            .refreshable { await viewModel.refresh() }
        }
        .task { await viewModel.start() }
        .translationTask(viewModel.configuration) { session in
            await viewModel.perform(session)
        }
    }
}
