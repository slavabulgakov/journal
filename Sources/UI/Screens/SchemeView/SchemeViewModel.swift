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
    private let schemes: [String: ActionLink.Scheme]
    private var coordinator: BaseModalCoordinator<[String: ActionLink.Scheme]>

    init(_ scheme: ActionLink.Scheme?, schemes: [String: ActionLink.Scheme], coordinator: BaseModalCoordinator<[String: ActionLink.Scheme]>) {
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
        var schemes = schemes
        if let scheme {
            schemes.removeValue(forKey: scheme.name)
        }
        let scheme = ActionLink.Scheme(name: name, urlPattern: urlPattern)
        guard force || !schemes.keys.contains(scheme.name) else {
            isAlertShown = true
            return
        }
        schemes[scheme.name] = scheme
        coordinator.dismissAndReturn(schemes)
    }

    func cancel() {
        coordinator.dismiss()
    }
}
