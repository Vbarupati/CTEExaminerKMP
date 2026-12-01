
import SwiftUI
import SharedLogic

// MARK: - Navigation Screens

enum Screen {
    case login
    case scan
    case settings
}

// MARK: - App State

@MainActor
final class AppState: ObservableObject {

    // Shared KMP dependency injection container
    let container: IosContainer

    @Published var screen: Screen = .login
    @Published var cameFromScan: Bool = false

    init() {
        container = IosContainer()
    }

    // MARK: - Navigation

    func goToScan() {
        screen = .scan
    }

    func goToLogin() {
        screen = .login
    }

    func openSettings(fromScan: Bool) {
        cameFromScan = fromScan
        screen = .settings
    }

    func closeSettings() {
        screen = cameFromScan ? .scan : .login
    }
}
