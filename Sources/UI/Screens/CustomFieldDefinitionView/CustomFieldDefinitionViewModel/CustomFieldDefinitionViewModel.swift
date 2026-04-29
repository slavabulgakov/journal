import CoreData
import SwiftUI
import UIKit
import Combine

final class CustomFieldDefinitionViewModel: BaseViewModel, EntityListener {
    @Published var isSaved = true
    @Published var keyboardPickers = [KeyboardPickerViewModel]()
    @Published var currentState: State {
        didSet {
            guard currentState != oldValue else { return }
            updateKeyboardPickers()
            updateSavedState()
        }
    }
    var actionListItems: [ActionListItem] {
        currentState.actions.map { action in
            ActionListItem(
                id: action.name,
                title: action.name,
                tap: {
                    self.coordinator.show(action, actions: self.currentState.actions) {
                        self.currentState.actions = $0
                    }
                },
                delete: {
                    self.currentState.remove(action)
                }
            )
        }
    }
    var name: String {
        didSet {
            currentState.name = name
        }
    }
    var navigationTitle: String {
        name.isEmpty ? "New field" : name
    }
    var entity: CustomFieldDefinition?
    var transformConfigRowText: String {
        "Transforms (\(currentState.transformConfig.values.map(\.transforms.count).reduce(0, +)))"
    }
    var isEditable: Bool { mode.isEditable }
    var isModal: Bool { mode.isModal }
    var exportEnabled: Bool { mode.exportEnabled }
    var regexListItems: [String] { currentState.regexes }
    var datesText: LocalizedStringKey? {
        guard let entity else { return nil }
        let edited = entity.edited
        let created = entity.created
        return "Last edited: \(edited, format: .full)\nCreated: \(created, format: .full)"
    }
    private let mode: Mode
    private let coordinator: CustomFieldDefinitionViewCoordinatorProtocol
    private let viewContext: NSManagedObjectContext
    private let holder: TransformConfigHolder
    private var cancellables = [AnyCancellable]()
    private var entityListenerCancellable: AnyCancellable?
    private var originalState: State

    init(mode: Mode, coordinator: CustomFieldDefinitionViewCoordinatorProtocol, contextProvider: ContextProvider, entityListenersManager: EntityListenersManager, holder: TransformConfigHolder) {
        viewContext = contextProvider.viewContext
        let customFieldDefinition = mode.customFieldDefinition?.object(from: viewContext)
        let state = State(customFieldDefinition)
        originalState = state
        currentState = originalState
        name = state.name
        entity = customFieldDefinition
        self.coordinator = coordinator
        self.mode = mode
        self.holder = holder
        super.init()
        entityListenerCancellable = entityListenersManager.add(listener: self)
        $keyboardPickers.map({ keyboards in
            Publishers
                .MergeMany(keyboards.map(\.objectWillChange))
                .receive(on: DispatchQueue.main)
        })
        .switchToLatest()
        .sink(receiveValue: { [weak self] _ in
            guard let self else { return }
            currentState.updateKeyboards(by: keyboardPickers)
        }).store(in: &cancellables)
        updateKeyboardPickers()
        updateSavedState()
    }

    func export() {
        run { () throws(JournalError) in
            let customFieldDefinition = try entity.unwrap()
            let transfer = TransferContainer(customFieldDefinition, systemInfo: SystemInfo())
            let data = try JournalError.wrap(JSONEncoder().encode(transfer))
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(transfer.content.name).fild")
            try JournalError.wrap(data.write(to: url))
            coordinator.shareFile(url)
        }
    }

    private func updateKeyboardPickers() {
        var keyboardPickers = [KeyboardPickerViewModel]()
        for variable in currentState.actions.variables {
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
            if name.isEmpty {
                throw JournalError.unexpected(localizedDescription: "Name cannot be empty")
            }
            if try hasCustomFieldDefinition(withName: name) {
                throw JournalError.expected(localizedDescription: "Custom field definition with this name already exists. Please choose another one.")
            }
            let entity = updateEntity(by: currentState)
            self.entity = entity
            originalState = currentState
            try viewContext.journal.save()
            updateSavedState()
            coordinator.dismissAndReturn(entity)
        }
    }

    private func updateEntity(by state: State) -> CustomFieldDefinition {
        let entity = if let entity {
            with(entity, configure: { $0.name = state.name })
        } else {
            CustomFieldDefinition.insert(into: viewContext, name: state.name)
        }
        entity.actions = state.actions
        entity.keyboards = state.keyboards
        entity.setRegexes(state.regexes)
        entity.transformConfig = state.transformConfig
        return entity
    }

    private func hasCustomFieldDefinition(withName name: String) throws(JournalError) -> Bool {
        var predicates = [
            NSPredicate(format: "%K == %@", #keyPath(CustomFieldDefinition.normalizedName), name.normalized)
        ]
        if let id = entity?.id {
            predicates.append(NSPredicate(format: "%K != %@", #keyPath(CustomFieldDefinition.id), id as CVarArg))
        }
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        let fetchRequest = CustomFieldDefinition.makeDefaultFetchRequest([predicate])
        return try JournalError.wrap(viewContext.count(for: fetchRequest)) > 0
    }

    func cancel() {
        entityListenerCancellable?.cancel()
        coordinator.dismiss()
    }

    func addAction() {
        coordinator.show(nil, actions: currentState.actions) {
            self.currentState.actions = $0
        }
    }

    private func updateSavedState() {
        isSaved = (currentState == originalState && mode.isEditable) || name.isEmpty
    }

    func updated(_ entity: CustomFieldDefinition) {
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
        holder.transformConfig = currentState.transformConfig
        holder.onTransformConfigChange = { [weak self] in
            self?.currentState.transformConfig = $0
        }
        coordinator.showTransformConfigView()
    }
}

private extension CustomFieldDefinitionViewModel.State {
    mutating func updateKeyboards(by keyboardPickers: [KeyboardPickerViewModel]) {
        let tuples = keyboardPickers.map({ ($0.variable, $0.keyboard) })
        keyboards = Dictionary(tuples, uniquingKeysWith: { first, _ in first })
    }
}
