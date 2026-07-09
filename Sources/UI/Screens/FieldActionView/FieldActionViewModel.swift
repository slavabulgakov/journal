import Combine

@MainActor
final class FieldActionViewModel: ObservableObject {
    @Published var name: String {
        didSet {
            updateDoneButtonState()
        }
    }
    @Published var urlTemplate: String {
        didSet {
            updateDoneButtonState()
        }
    }
    @Published var isAlertShown = false
    var isDoneDisabled = true
    var navigationTitle: String {
        name.isEmpty ? "New Field Action" : name
    }
    var alertMessage: String {
        "The field action with name `\(name)` already exists."
    }
    private let action: CustomFieldDefinition.Action?
    private let actions: [CustomFieldDefinition.Action]
    private var coordinator: EmptyRouteModalCoordinator<[CustomFieldDefinition.Action]>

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
        let action = CustomFieldDefinition.Action(
            name: name.trimmingCharacters(in: .whitespaces),
            urlTemplate: urlTemplate.trimmingCharacters(in: .whitespaces)
        )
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

    private func updateDoneButtonState() {
        isDoneDisabled = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        urlTemplate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
