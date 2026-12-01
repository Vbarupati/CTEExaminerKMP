
import SwiftUI
import SharedLogic

@MainActor
final class ScanViewModel: ObservableObject {

    @Published var state: HomeState

    private let store: HomeStoreIos

    init(container: IosContainer) {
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
        store.scan(qrValue: code)
    }

    func clearResult() {
        store.clearResult()
    }

    func logout() {
        store.logout(onDone: {})
    }
}
