
import SwiftUI
import SharedLogic

@main
struct iOSApp: App {

    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
        }
    }
}
