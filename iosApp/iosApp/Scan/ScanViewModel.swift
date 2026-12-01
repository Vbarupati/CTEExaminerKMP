
import SwiftUI
import SharedLogic

@MainActor
final class ScanViewModel: ObservableObject {

    @Published var state: HomeState

    private let store: HomeStoreIos
    let container: IosContainer

    private(set) var lastScannedCode: String?

    init(container: IosContainer) {
        self.container = container

        let homeStore = container.makeHomeStore()
        self.store = homeStore
        self.state = homeStore.current

        homeStore.observe { [weak self] newState in
            self?.state = newState
        }
    }

    var examinerName: String {
        state.userInfo?.fullName ?? ""
    }

    func onScan(_ code: String) {
        let trimmedCode = code.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedCode.isEmpty else { return }

        lastScannedCode = trimmedCode
        store.scan(qrValue: trimmedCode)
    }

    func clearResult() {
        store.clearResult()
        lastScannedCode = nil
    }

    func logout() {
        store.logout(onDone: {})
    }
}
