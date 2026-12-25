import SwiftUI

@main
struct BridgeTalkApp: App {
    private let environment = AppEnvironment.live

    var body: some Scene {
        WindowGroup {
            RootView(environment: environment)
        }
    }
}
