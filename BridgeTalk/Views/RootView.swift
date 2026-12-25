import SwiftUI

struct RootView: View {
    let environment: AppEnvironment

    var body: some View {
        TabView {
            ConverseView(viewModel: environment.makeConverseViewModel())
                .tabItem { Label("Converse", systemImage: "bubble.left.and.text.bubble.right") }
            PhrasebookView(viewModel: environment.makePhrasebookViewModel())
                .tabItem { Label("Phrasebook", systemImage: "book.closed") }
            LanguagesView(viewModel: environment.makeLanguagesViewModel())
                .tabItem { Label("Languages", systemImage: "globe") }
        }
    }
}
