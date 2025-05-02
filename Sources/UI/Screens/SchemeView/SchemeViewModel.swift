import CoreData
import Combine

@MainActor
final class SchemeViewModel: ObservableObject {
    @Published var name: String
    @Published var urlPattern: String
    @Published var isAlertShown = false
    var alertMessage: String {
        "The scheme with name `\(name)` is already exist. Do you want to replace existent transformation?"
    }
    private let scheme: ActionLink.Scheme?
    private let schemes: [ActionLink.Scheme]
    private var coordinator: OldBaseModalCoordinator<[ActionLink.Scheme]>

    init(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], coordinator: OldBaseModalCoordinator<[ActionLink.Scheme]>) {
        name = scheme?.name ?? ""
        urlPattern = scheme?.urlPattern ?? ""
        self.scheme = scheme
        self.schemes = schemes
        self.coordinator = coordinator
    }

    func done() {
        update(force: false)
    }

    func replace() {
        update(force: true)
    }
    
    private func update(force: Bool) {
        var schemes = Set(schemes)
        if let scheme {
            schemes.remove(scheme)
        }
        let scheme = ActionLink.Scheme(name: name, urlPattern: urlPattern)
        guard force || !schemes.contains(scheme) else {
            isAlertShown = true
            return
        }
        schemes.update(with: scheme)
        coordinator.dismissAndReturn(Array(schemes))
    }

    func cancel() {
        coordinator.dismiss()
    }
}
