import CoreData
import UIKit
import Combine

final class ActionLinkViewModel: BaseViewModel, EntityListener {
    enum Mode {
        case add
        case edit
        case `import`
    }

    let exportDisabled: Bool
    @Published var isSaved = true
    @Published var keyboardPickers = [KeyboardPickerViewModel]()
    @Published var currentState: State {
        didSet {
            guard currentState != oldValue else { return }
            updateKeyboardPickers()
            checkIsSaved()
        }
    }
    var schemeListItems: [SchemeListItem] {
        currentState.schemes.values.map { scheme in
            SchemeListItem(
                id: scheme.name,
                title: scheme.name,
                tap: {
                    self.coordinator.show(scheme, schemes: self.currentState.schemes) {
                        self.currentState.schemes = $0
                    }
                },
                delete: {
                    self.currentState.remove(scheme)
                }
            )
        }
    }
    var title: String {
        didSet {
            currentState.title = title
        }
    }
    var entity: ActionLink?
    var transformationsRowText: String {
        "Transformations (\(currentState.variablesTransformations.map(\.transformations.count).reduce(0, +)))"
    }
    var isEditable: Bool { mode != .import }
    var isModal: Bool { mode == .import || mode == .add }
    var regexListItems: [String] { currentState.regexes }
    private let mode: Mode
    private let coordinator: ActionLinkViewCoordinatorProtocol
    private let viewContext: NSManagedObjectContext
    private var cancellables = [AnyCancellable]()
    private var originalState: State

    init(actionLink: ActionLink?, coordinator: ActionLinkViewCoordinatorProtocol, mode: Mode, contextProvider: ContextProvider, entityListenersManager: EntityListenersManager) {
        let state = State(actionLink)
        originalState = state
        currentState = originalState
        title = state.title
        viewContext = contextProvider.viewContext
        entity = actionLink
        self.coordinator = coordinator
        self.mode = mode
        exportDisabled = actionLink == nil
        super.init()
        entityListenersManager.add(listener: self).store(in: &cancellables)
        $keyboardPickers.flatMap({ keyboards in
            Publishers
                .MergeMany(keyboards.map(\.objectWillChange))
                .receive(on: DispatchQueue.main)
        }).sink(receiveValue: { [weak self] _ in
            guard let self else { return }
            updateKeyboardPickers()
            checkIsSaved()
        }).store(in: &cancellables)
        updateKeyboardPickers()
        checkIsSaved()
    }

    func export() {
        run { () throws(JournalError) in
            let actionLink = try entity.unwrap()
            let transfer = TransferContainer(actionLink, systemInfo: SystemInfo())
            let data = try JournalError.wrap(JSONEncoder().encode(transfer))
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(transfer.content.title).fild")
            try JournalError.wrap(data.write(to: url))
            coordinator.shareFile(url)
        }
    }

    private func updateKeyboardPickers() {
        var keyboardPickers = [KeyboardPickerViewModel]()
        var keyboards = [String: UIKeyboardType]()
        for variable in currentState.schemes.variables {
            let keyboard = currentState.keyboards[variable]
            let picker = self.keyboardPickers.first(where: { $0.variable == variable }) ?? KeyboardPickerViewModel(variable: variable, keyboard: keyboard ?? .default)
            keyboardPickers.append(picker)
            keyboards[variable] = picker.keyboard
        }
        self.keyboardPickers = keyboardPickers
        currentState.keyboards = keyboards
    }

    func saveButtonTap() {
        run { () throws(JournalError) in
            if title.isEmpty {
                throw JournalError.unexpected(localizedDescription: "Title cannot be empty")
            }
            let entity = entity ?? ActionLink.insert(into: viewContext)
            entity.fill(by: currentState)
            self.entity = entity
            originalState = currentState
            try viewContext.journal.saveIfNeeded()
            checkIsSaved()
            coordinator.dismissAndReturn(entity)
        }
    }

    func cancel() {
        coordinator.dismiss()
    }

    func addScheme() {
        coordinator.show(nil, schemes: currentState.schemes) {
            self.currentState.schemes = $0
        }
    }

    private func checkIsSaved() {
        isSaved = (currentState == originalState && mode != .import) || title.isEmpty
    }

    func updated(_ entity: ActionLink) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        originalState = State(entity)
        currentState = originalState
    }
    
    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    func addRegex() {
        coordinator.editRegex(nil, regexes: regexListItems) { [weak self] regexes in
            guard let self else { return }
            currentState.regexes = regexes
        }
    }

    func editRegex(_ regex: String) {
        coordinator.editRegex(regex, regexes: regexListItems) { [weak self] regexes in
            guard let self else { return }
            currentState.regexes = regexes
        }
    }

    func deleteRegex(_ regex: String) {
        currentState.regexes.removeAll(where: { $0 == regex })
    }

    func showTransformations() {
        coordinator.showTransformationsView(
            variablesTransformations: currentState.variablesTransformations,
            onVariablesTransformationsChange: {
                self.currentState.variablesTransformations = $0
            }
        )
    }
}

private extension ActionLink {
    func fill(by state: ActionLinkViewModel.State) {
        title = state.title
        removeAllSchemes()
        for scheme in state.schemes.values {
            insert(scheme)
        }
        keyboards = state.keyboards
        setRegexes(state.regexes)
        variablesTransformations = state.variablesTransformations
    }
}
