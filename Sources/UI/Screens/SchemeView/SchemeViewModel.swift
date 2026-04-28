import CoreData
import Combine

@MainActor
final class SchemeViewModel: ObservableObject {
    @Published var name: String
    @Published var urlPattern: String
    @Published var isAlertShown = false
    var alertMessage: String {
        "The scheme with name `\(name)` is already exist."
    }
    private let scheme: CustomFieldDefinition.Scheme?
    private let schemes: [CustomFieldDefinition.Scheme]
    private var coordinator: BaseModalCoordinator<[CustomFieldDefinition.Scheme]>

    init(_ scheme: CustomFieldDefinition.Scheme?, schemes: [CustomFieldDefinition.Scheme], coordinator: BaseModalCoordinator<[CustomFieldDefinition.Scheme]>) {
        name = scheme?.name ?? ""
        urlPattern = scheme?.urlPattern ?? ""
        self.scheme = scheme
        self.schemes = schemes
        self.coordinator = coordinator
    }

    func done() {
        var schemes = schemes
        var index = schemes.count
        if let scheme, let i = schemes.firstIndex(of: scheme) {
            index = i
            schemes.removeAll(where: { $0.name == scheme.name })
        }
        let scheme = CustomFieldDefinition.Scheme(name: name.trimmingCharacters(in: .whitespaces), urlPattern: urlPattern)
        if schemes.contains(where: { $0.name == scheme.name }) {
            isAlertShown = true
            return
        }
        schemes.insert(scheme, at: index)
        coordinator.dismissAndReturn(schemes)
    }

    func cancel() {
        coordinator.dismiss()
    }
}
