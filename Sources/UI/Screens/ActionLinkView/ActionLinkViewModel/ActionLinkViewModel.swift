import CoreData
import UIKit
import Combine

final class ActionLinkViewModel: BaseViewModel, EntityListener {
    @Published var isSaved = true
    @Published var keyboardPickers = [KeyboardPickerViewModel]()
    @Published var currentState: State {
        didSet {
            guard currentState != oldValue else { return }
            updateKeyboardPickers()
            updateSavedState()
        }
    }
    var schemeListItems: [SchemeListItem] {
        currentState.schemes.map { scheme in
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
    var transformConfigRowText: String {
        "Transforms (\(currentState.transformConfig.values.map(\.transforms.count).reduce(0, +)))"
    }
    var isEditable: Bool { mode.isEditable }
    var isModal: Bool { mode.isModal }
    var exportEnabled: Bool { mode.exportEnabled }
    var regexListItems: [String] { currentState.regexes }
    private let mode: Mode
    private let coordinator: ActionLinkViewCoordinatorProtocol
    private let viewContext: NSManagedObjectContext
    private var cancellables = [AnyCancellable]()
    private var originalState: State

    init(mode: Mode, coordinator: ActionLinkViewCoordinatorProtocol, onFinish: PassthroughSubject<Void, Never>?, contextProvider: ContextProvider, entityListenersManager: EntityListenersManager) {
        let state = State(mode.actionLink)
        originalState = state
        currentState = originalState
        title = state.title
        viewContext = contextProvider.viewContext
        entity = mode.actionLink
        self.coordinator = coordinator
        self.mode = mode
        super.init()
        entityListenersManager.add(listener: self).store(in: &cancellables)
        $keyboardPickers.flatMap({ keyboards in
            Publishers
                .MergeMany(keyboards.map(\.objectWillChange))
                .receive(on: DispatchQueue.main)
        }).sink(receiveValue: { [weak self] _ in
            guard let self else { return }
            currentState.updateKeyboards(by: keyboardPickers)
        }).store(in: &cancellables)
        updateKeyboardPickers()
        updateSavedState()

        onFinish?.sink { [weak self] _ in
            guard let self else { return }
            if viewContext.hasChanges {
                viewContext.rollback()
            }
        }.store(in: &cancellables)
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
        for variable in currentState.schemes.variables {
            let keyboard = currentState.keyboards[variable]
            let picker = self.keyboardPickers.first(where: { $0.variable == variable }) ?? KeyboardPickerViewModel(variable: variable, keyboard: keyboard ?? .default)
            keyboardPickers.append(picker)
        }
        keyboardPickers.sort(by: { $0.variable.compare($1.variable) == .orderedAscending })
        if self.keyboardPickers != keyboardPickers {
            self.keyboardPickers = keyboardPickers
        }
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
            try viewContext.journal.save()
            updateSavedState()
            coordinator.dismiss()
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

    private func updateSavedState() {
        isSaved = (currentState == originalState && mode.isEditable) || title.isEmpty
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

    func showTransformConfigView() {
        coordinator.showTransformConfigView(transformConfig: currentState.transformConfig) {
            self.currentState.transformConfig = $0
        }
    }
}

private extension ActionLink {
    func fill(by state: ActionLinkViewModel.State) {
        title = state.title
        schemes = state.schemes
        keyboards = state.keyboards
        setRegexes(state.regexes)
        transformConfig = state.transformConfig
    }
}

private extension ActionLinkViewModel.State {
    mutating func updateKeyboards(by keyboardPickers: [KeyboardPickerViewModel]) {
        let tuples = keyboardPickers.map({ ($0.variable, $0.keyboard) })
        keyboards = Dictionary(tuples, uniquingKeysWith: { first, _ in first })
    }
}
