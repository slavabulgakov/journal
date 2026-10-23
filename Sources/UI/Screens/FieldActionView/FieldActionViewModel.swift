import Combine

@MainActor
final class FieldActionViewModel: ObservableObject {
    @Published var name: String
    @Published var urlTemplate: String
    @Published var isAlertShown = false
    var isDoneDisabled: Bool { trimmedName.isEmpty || trimmedURLTemplate.isEmpty }
    var navigationTitle: String {
        trimmedName.isEmpty ? String(localized: "New field action") : trimmedName
    }
    var alertMessage: String {
        "The field action with name `\(trimmedName)` already exists."
    }
    private let action: CustomFieldDefinition.Action?
    private let actions: [CustomFieldDefinition.Action]
    private var coordinator: EmptyRouteModalCoordinator<[CustomFieldDefinition.Action]>
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var trimmedURLTemplate: String { urlTemplate.trimmingCharacters(in: .whitespacesAndNewlines) }

    init(_ action: CustomFieldDefinition.Action?, actions: [CustomFieldDefinition.Action], coordinator: EmptyRouteModalCoordinator<[CustomFieldDefinition.Action]>) {
        name = action?.name ?? ""
        urlTemplate = action?.urlTemplate ?? ""
        self.action = action
        self.actions = actions
        self.coordinator = coordinator
    }

    func done() {
        var actions = actions
        var index = actions.count
        if let action, let i = actions.firstIndex(of: action) {
            index = i
            actions.removeAll(where: { $0.name == action.name })
        }
        let action = CustomFieldDefinition.Action(name: trimmedName, urlTemplate: trimmedURLTemplate)
        if actions.contains(where: { $0.name == action.name }) {
            isAlertShown = true
            return
        }
        actions.insert(action, at: index)
        coordinator.dismissAndReturn(actions)
    }

    func cancel() {
        coordinator.dismiss()
    }
}
