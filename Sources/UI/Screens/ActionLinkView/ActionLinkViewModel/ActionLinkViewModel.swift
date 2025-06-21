import CoreData
import UIKit
import Combine

final class ActionLinkViewModel: BaseViewModel, EntityListener {
    enum Mode {
        case add
        case edit
        case `import`
    }

    @Published var schemes: [ActionLink.Scheme] {
        didSet {
            updateVariablesTransformations()
            updateKeyboardPickers()
            checkIsSaved()
        }
    }
    var schemeListItems: [SchemeListItem] {
        schemes.map { scheme in
            SchemeListItem(
                id: scheme.name,
                title: scheme.name,
                tap: {
                    self.coordinator.show(scheme, schemes: self.schemes) {
                        self.schemes = $0
                    }
                },
                delete: {
                    self.schemes.removeAll(where: { $0.name == scheme.name })
                }
            )
        }
    }
    @Published var title: String {
        didSet {
            checkIsSaved()
        }
    }
    @Published var isSaved = true
    @Published var keyboardPickers: [KeyboardPickerViewModel]
    var entity: ActionLink?
    var variablesTransformations = [ActionLink.VariableTransformations]() {
        didSet {
            checkIsSaved()
        }
    }
    var transformationsRowText: String {
        "Transformations (\(variablesTransformations.map(\.transformations.count).reduce(0, +)))"
    }
    var isEditable: Bool { mode != .import }
    var isModal: Bool { mode == .import || mode == .add }
    let exportDisabled: Bool
    private let mode: Mode
    private let coordinator: ActionLinkViewCoordinatorProtocol
    private let viewContext: NSManagedObjectContext
    @Published private(set) var regexListItems: [String] {
        didSet {
            checkIsSaved()
        }
    }
    private var savedRegexListItems: [String] {
        entity?.regexes ?? []
    }
    private var cancellables = [AnyCancellable]()
    private var savedTitle: String {
        entity?.title ?? ""
    }
    private var savedKeyboards: [String: UIKeyboardType] {
        entity?.keyboards ?? [:]
    }

    init(actionLink: ActionLink?, coordinator: ActionLinkViewCoordinatorProtocol, mode: Mode, contextProvider: ContextProvider, entityListenersManager: EntityListenersManager) {
        title = actionLink?.title ?? ""
        viewContext = contextProvider.viewContext
        self.entity = actionLink
        self.coordinator = coordinator
        self.mode = mode
        keyboardPickers = entity?.keyboards.map(KeyboardPickerViewModel.init) ?? []
        schemes = (entity?.schemes).map(Array.init) ?? []
        exportDisabled = actionLink == nil
        regexListItems = actionLink?.regexes ?? []
        super.init()
        entityListenersManager.add(listener: self).store(in: &cancellables)
        $keyboardPickers.flatMap({ keyboards in
            Publishers
                .MergeMany(keyboards.map(\.objectWillChange))
                .receive(on: DispatchQueue.main)
        }).sink(receiveValue: { [weak self] _ in
            self?.checkIsSaved()
        }).store(in: &cancellables)
        updateKeyboardPickers()
        updateVariablesTransformations()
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
        keyboardPickers = schemes.variables.map({ variable in
            keyboardPickers.first(where: { $0.variable == variable }) ?? KeyboardPickerViewModel(variable: variable, keyboard: .default)
        })
    }

    private func updateVariablesTransformations() {
        var result = Set<ActionLink.VariableTransformations>(variablesTransformations)
        for variableTransformations in entity?.variablesTransformations ?? [] {
            guard result.first(where: { $0.variable == variableTransformations.variable }) == nil else { continue }
            result.insert(variableTransformations)
        }
        for variable in schemes.variables {
            guard result.first(where: { $0.variable == variable }) == nil else { continue }
            result.insert(ActionLink.VariableTransformations(variable: variable, transformations: []))
        }
        variablesTransformations = Array(result)
    }

    func saveButtonTap() {
        run { () throws(JournalError) in
            if title.isEmpty {
                throw JournalError.unexpected(localizedDescription: "Title cannot be empty")
            }
            let entity = entity ?? ActionLink.insert(into: viewContext)
            entity.title = title
            entity.removeAllSchemes()
            for scheme in schemes {
                entity.insert(scheme)
            }
            entity.keyboards = Dictionary(keyboardPickers.map({ ($0.variable, $0.keyboard) }), uniquingKeysWith: { first, _ in first })
            entity.setRegexes(regexListItems)
            entity.variablesTransformations = variablesTransformations
            self.entity = entity
            try viewContext.journal.saveIfNeeded()
            checkIsSaved()
            coordinator.dismissAndReturn(entity)
        }
    }

    func cancel() {
        coordinator.dismiss()
    }

    func addScheme() {
        coordinator.show(nil, schemes: schemes) {
            self.schemes = $0
        }
    }

    private func checkIsSaved() {
        let keyboards = Dictionary(keyboardPickers.map({ ($0.variable, $0.keyboard) }), uniquingKeysWith: { first, _ in first })
        isSaved = (
            savedTitle == title && 
            Set(schemes.map({ $0.name + $0.urlPattern })) == Set(entity?.schemes.map({ $0.name + $0.urlPattern }) ?? []) &&
            keyboards == savedKeyboards &&
            Set(regexListItems) == Set(savedRegexListItems) &&
            Set(arrayLiteral: variablesTransformations.flatMap(\.transformations)) == Set(arrayLiteral: entity?.variablesTransformations.flatMap(\.transformations) ?? []) &&
            mode != .import
        ) || title.isEmpty
    }

    func updated(_ entity: ActionLink) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        schemes = Array(entity.schemes)
        title = entity.title
    }
    
    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    func addRegex() {
        coordinator.editRegex(nil, regexes: regexListItems) { [weak self] regexes in
            guard let self else { return }
            regexListItems = regexes
        }
    }

    func editRegex(_ regex: String) {
        coordinator.editRegex(regex, regexes: regexListItems) { [weak self] regexes in
            guard let self else { return }
            regexListItems = regexes
        }
    }

    func deleteRegex(_ regex: String) {
        regexListItems.removeAll(where: { $0 == regex })
    }

    func showTransformations() {
        coordinator.showTransformationsView(
            variablesTransformations: variablesTransformations,
            onVariablesTransformationsChange: {
                self.variablesTransformations = $0
            }
        )
    }
}
