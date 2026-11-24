import CoreData
import SwiftUI
import UIKit
import Combine

final class CustomFieldDefinitionViewModel: BaseViewModel, EntityListener {
    @Published var isSaveDisabled = true
    @Published var keyboardPickers = [KeyboardPickerViewModel]()
    @Published var isIdentifierInputShown = false
    var identifier: String {
        get { currentState.identifier }
        set {
            let normalized = newValue.normalized
            guard currentState.identifier != normalized else {
                objectWillChange.send()
                return
            }
            currentState.identifier = normalized
        }
    }
    @Published var currentState: State {
        didSet {
            guard currentState != oldValue else { return }
            name = currentState.name
            identifier = currentState.identifier
            updateKeyboardPickers()
            updateSavedState()
        }
    }
    var actionListItems: [ActionListItem] {
        currentState.actions.map { action in
            ActionListItem(
                id: action.name,
                title: action.name,
                subtitle: action.urlTemplate,
                tap: {
                    self.coordinator?.show(action, actions: self.currentState.actions) {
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
            guard currentState.name != trimmedName else { return }
            currentState.name = trimmedName
            if !isIdentifierInputShown && entity == nil {
                currentState.identifier = trimmedName.normalized
            }
        }
    }
    var entity: CustomFieldDefinition?
    var isEditable: Bool { mode.isEditable }
    var isModal: Bool { mode.isModal }
    var exportEnabled: Bool { mode.exportEnabled }
    var regexListItems: [String] { currentState.regexes }
    var isKeyboardPickerDisabled: Bool { currentState.isKeyboardPickerDisabled }
    var datesText: LocalizedStringKey? {
        guard let entity else { return nil }
        let edited = entity.edited
        let created = entity.created
        return "Last edited: \(edited, format: .full)\nCreated: \(created, format: .full)"
    }
    var isCancelButtonShown: Bool { isModal || (mode.isEditable && currentState != originalState) }
    private let mode: Mode
    private weak var coordinator: CustomFieldDefinitionViewCoordinatorProtocol?
    private let viewContext: NSManagedObjectContext
    private var cancellables = [AnyCancellable]()
    private var entityListenerCancellable: AnyCancellable?
    private var originalState: State
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private let analytics: AnalyticsManagerProtocol

    init(mode: Mode, coordinator: CustomFieldDefinitionViewCoordinatorProtocol, contextProvider: ContextProvider, entityListenersManager: EntityListenersManager, analytics: AnalyticsManagerProtocol) {
        viewContext = contextProvider.viewContext
        let state: State
        switch mode {
        case .add:
            state = State(nil)
        case .edit(let entityID):
            let entity = entityID.object(from: viewContext)
            state = State(entity)
            self.entity = entity
        case .import(let s):
            state = s
        }
        originalState = state
        currentState = originalState
        name = state.name
        self.coordinator = coordinator
        self.mode = mode
        self.analytics = analytics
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

    func trackSeenEvent() {
        switch mode {
        case .add:
            analytics.track(CustomFieldDefinitionTracking.Screen.add)
        case .edit:
            analytics.track(CustomFieldDefinitionTracking.Screen.edit)
        case .import:
            analytics.track(CustomFieldDefinitionTracking.Screen.import)
        }
    }

    func export() {
        run { () throws(JournalError) in
            let customFieldDefinition = try entity.unwrap()
            let transfer = TransferContainer(customFieldDefinition, systemInfo: SystemInfo())
            let data = try JSONEncoder().journal.encode(transfer)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(transfer.content.name).fild")
            try JournalError.wrap(data.write(to: url))
            analytics.track(CustomFieldDefinitionTracking.Event.exported)
            coordinator?.shareFile(url)
        }
    }

    private func updateKeyboardPickers() {
        var keyboardPickers = [KeyboardPickerViewModel]()
        for variable in currentState.actions.variables {
            let keyboard = currentState.keyboards[variable]
            let picker: KeyboardPickerViewModel
            if let p = self.keyboardPickers.first(where: { $0.variable == variable }) {
                p.keyboard = keyboard ?? .default
                picker = p
            } else {
                picker = KeyboardPickerViewModel(variable: variable, keyboard: keyboard ?? .default)
            }
            keyboardPickers.append(picker)
        }
        keyboardPickers.sort(by: { $0.variable.compare($1.variable) == .orderedAscending })
        if self.keyboardPickers != keyboardPickers {
            self.keyboardPickers = keyboardPickers
        }
    }

    func saveButtonTap() {
        run { () throws(JournalError) in
            if trimmedName.isEmpty || identifier.isEmpty {
                throw .unexpected("Name and identifier cannot be empty.")
            }
            if try hasCustomFieldDefinitionWithIdentifier {
                throw .expected("A field with the identifier \"\(identifier)\" already exists. Please choose a different identifier.")
            }
            let isNew = entity == nil
            let entity = updateEntity(by: currentState)
            self.entity = entity
            originalState = currentState
            try viewContext.journal.save()
            updateSavedState()
            if isNew {
                analytics.track(CustomFieldDefinitionTracking.Event.created)
            } else {
                analytics.track(CustomFieldDefinitionTracking.Event.updated)
            }

            coordinator?.dismissAndReturn(entity)
        }
    }

    private func updateEntity(by state: State) -> CustomFieldDefinition {
        let entity = entity ?? CustomFieldDefinition.insert(into: viewContext, name: state.name, identifier: state.identifier)
        entity.change(name: state.name, identifier: state.identifier, keyboards: state.keyboards, actions: state.actions, regexes: state.regexes)
        return entity
    }

    private var hasCustomFieldDefinitionWithIdentifier: Bool {
        get throws(JournalError) {
            var predicates = [
                NSPredicate(format: "%K == %@", #keyPath(CustomFieldDefinition.identifier), identifier)
            ]
            if let id = entity?.id {
                predicates.append(NSPredicate(format: "%K != %@", #keyPath(CustomFieldDefinition.id), id as CVarArg))
            }
            let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
            let fetchRequest = CustomFieldDefinition.makeDefaultFetchRequest([predicate])
            return try viewContext.journal.count(for: fetchRequest) > 0
        }
    }

    func cancel() {
        if isModal {
            entityListenerCancellable?.cancel()
            coordinator?.dismiss()
        } else {
            currentState = originalState
        }
    }

    func addAction() {
        coordinator?.show(nil, actions: currentState.actions) { [weak self] in
            self?.analytics.track(CustomFieldDefinitionTracking.Event.actionSaved)
            self?.currentState.actions = $0
        }
    }

    private func updateSavedState() {
        isSaveDisabled = (currentState == originalState && mode.isEditable) || trimmedName.isEmpty || identifier.isEmpty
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
        coordinator?.editRegex(nil, regexes: regexListItems) { [weak self] regexes in
            guard let self else { return }
            analytics.track(CustomFieldDefinitionTracking.Event.regexAdded)
            currentState.regexes = regexes
        }
    }

    func editRegex(_ regex: String) {
        coordinator?.editRegex(regex, regexes: regexListItems) { [weak self] regexes in
            guard let self else { return }
            analytics.track(CustomFieldDefinitionTracking.Event.regexEdited)
            currentState.regexes = regexes
        }
    }

    func deleteRegex(_ regex: String) {
        analytics.track(CustomFieldDefinitionTracking.Event.regexDeleted)
        currentState.regexes.removeAll(where: { $0 == regex })
    }

    func open(url: URL) -> OpenURLAction.Result {
        guard url.absoluteString == "change" else {
            return .discarded
        }
        DispatchQueue.main.async {
            self.toggleUseCustomIdentifier()
        }
        return .handled
    }

    private func toggleUseCustomIdentifier() {
        isIdentifierInputShown.toggle()
        guard !isIdentifierInputShown else { return }
        if let entity {
            identifier = entity.identifier
        } else {
            identifier = trimmedName.normalized
        }
    }
}

private extension CustomFieldDefinitionViewModel.State {
    mutating func updateKeyboards(by keyboardPickers: [KeyboardPickerViewModel]) {
        let tuples = keyboardPickers.map({ ($0.variable, $0.keyboard) })
        keyboards = Dictionary(tuples, uniquingKeysWith: { first, _ in first })
    }
}
