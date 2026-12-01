import Foundation
import SharedLogic

@MainActor
final class ResultViewModel: ObservableObject {

    enum State {
        case loading
        case error(message: String, sessionExpired: Bool)
        case success(info: Examinee)
    }

    @Published var state: State = .loading

    private let store: HomeStoreIos
    private let code: String

    init(container: IosContainer, code: String) {
        self.store = container.makeHomeStore()
        self.code = code
        store.observe { [weak self] s in self?.apply(s) }
    }

    func load() {
        state = .loading
        store.scan(qrValue: code)     // wrapper method is scan(qrValue:)
    }

    private func apply(_ s: HomeState) {
        if s.isLoading {
            state = .loading
        } else if let examinee = s.examinee {
            state = .success(info: examinee)
        } else if let message = s.errorMessage {
            state = .error(message: message, sessionExpired: s.sessionExpired)
        }
    }
}
