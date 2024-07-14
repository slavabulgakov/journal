import CoreData
import UIKit
import Combine

final class ActionLinkViewModel: BaseViewModel, EntityListener {
    @Published var schemes = [Scheme]() {
        didSet {
            updateVariablesTransformations()
            checkIsSaved()
        }
    }
    var schemeListItems: [SchemeListItem] {
        schemes.map { entity in
            SchemeListItem(
                id: entity.id,
                title: entity.name,
                tap: { [weak self] in
                    guard let self else { return }
                    coordinator.editScheme(entity) { [weak self] in
                        self?.fetchIfNeeded()
                    }
                },
                delete: { [weak self] in
                    self?.schemes.removeAll(where: { $0.id == entity.id })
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
    private var savedVariablesTransformations = [ActionLink.VariableTransformations]()
    private let coordinator: ActionLinkViewCoordinator
    private let context: NSManagedObjectContext
    @Published private(set) var regexListItems = [RegexListItem]() {
        didSet {
            checkIsSaved()
        }
    }
    private var savedRegexListItems = [RegexListItem]() {
        didSet {
            checkIsSaved()
        }
    }
    private var cancellables = [AnyCancellable]()
    private var dataSource: DataSource<Scheme>?
    private var savedSchemes = [Scheme]() {
        didSet {
            checkIsSaved()
        }
    }
    private var savedTitle: String {
        entity?.name ?? ""
    }
    private var savedKeyboards: [String: UIKeyboardType] {
        entity?.keyboards ?? [:]
    }

    init(_ coreData: CoreData, actionLink: ActionLink?, coordinator: ActionLinkViewCoordinator) {
        title = actionLink?.name ?? ""
        context = coreData.viewContext
        self.entity = actionLink
        self.coordinator = coordinator
        if let entity = entity {
            let fetchRequest = Scheme.makeDefaultFetchRequest(format: "ANY actionLinks.id == %@", args: entity.id as CVarArg)
            dataSource = DataSource(coreData.viewContext, fetchRequest: fetchRequest)
        }
        keyboardPickers = entity?.keyboards.map(KeyboardPickerViewModel.init) ?? []
        super.init()
        coreData.add(listener: self).store(in: &cancellables)
        dataSource?.$items.sink(receiveValue: { [weak self] items in
            guard let self = self else { return }
            self.schemes = items
            self.savedSchemes = items
        }).store(in: &cancellables)
        $keyboardPickers.flatMap({ keyboards in
            Publishers
                .MergeMany(keyboards.map(\.objectWillChange))
                .receive(on: DispatchQueue.main)
        }).sink(receiveValue: { [weak self] _ in
            self?.checkIsSaved()
        }).store(in: &cancellables)
        $schemes.dropFirst().sink(receiveValue: { [weak self] schemes in
            guard let self else { return }
            self.keyboardPickers = schemes.variables.map({ variable in
                self.keyboardPickers.first(where: { $0.variable == variable }) ?? KeyboardPickerViewModel(variable: variable, keyboard: .default)
            })
        }).store(in: &cancellables)
        regexListItems = (actionLink?.regexes ?? []).map({ makeRegexListItem(regex: $0) })
        savedRegexListItems = regexListItems
        savedVariablesTransformations = variablesTransformations
        checkIsSaved()
    }

    private func updateVariablesTransformations() {
        var result = Set<ActionLink.VariableTransformations>(variablesTransformations)
        for variableTransformations in entity?.variablesTransformations ?? [] {
            guard result.first(where: { $0.variable == variableTransformations.variable }) == nil else { continue }
            result.insert(variableTransformations)
        }
        for variable in entity?.schemes.variables ?? [] {
            guard result.first(where: { $0.variable == variable }) == nil else { continue }
            result.insert(ActionLink.VariableTransformations(variable: variable, transformations: []))
        }
        variablesTransformations = Array(result)
    }

    func fetchIfNeeded() {
        guard isSaved else { return }
        log()
        run {
            try dataSource?.fetch()
        }
    }

    func saveButtonTap() {
        run {
            if title.isEmpty {
                throw JournalError.unexpected(localizedDescription: "Title cannot be empty")
            }
            let entity = entity ?? ActionLink.insert(into: context)
            entity.name = title
            entity.removeAllSchemes()
            for scheme in schemes {
                entity.insert(scheme)
            }
            entity.keyboards = Dictionary(keyboardPickers.map({ ($0.variable, $0.keyboard) }), uniquingKeysWith: { first, _ in first })
            entity.setRegexes(regexListItems.map(\.regex))
            savedRegexListItems = regexListItems
            entity.setVariablesTransformations(variablesTransformations)
            savedVariablesTransformations = variablesTransformations
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            checkIsSaved()
            coordinator.dismissAndReturn(entity)
        }
    }

    @MainActor 
    func cancel() {
        coordinator.dismiss()
    }

    @MainActor 
    func addScheme() {
        coordinator.selectScheme() { scheme in
            if !self.schemes.contains(where: { $0.id == scheme.id }) {
                self.schemes.append(scheme)
            }
        }
    }

    private func checkIsSaved() {
        let keyboards = Dictionary(keyboardPickers.map({ ($0.variable, $0.keyboard) }), uniquingKeysWith: { first, _ in first })
        isSaved = (
            savedTitle == title && 
            Set(schemes.map(\.id)) == Set(savedSchemes.map(\.id)) &&
            keyboards == savedKeyboards &&
            Set(regexListItems) == Set(savedRegexListItems) &&
            Set(variablesTransformations) == Set(savedVariablesTransformations)
        ) || title.isEmpty
    }

    func updated(_ entity: ActionLink) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.name
        log(log: "entity.name: \(entity.name)")
    }
    
    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    func addRegex(_ regex: String) {
        coordinator.editRegex(regex) { [weak self] regex in
            guard let self else { return }
            regexListItems.append(makeRegexListItem(regex: regex))
        }
    }

    private func makeRegexListItem(regex: String, id: UUID = UUID()) -> RegexListItem {
        RegexListItem(id: id, regex: regex, tap: { [weak self] in
            self?.editRegex(id: id)
        }, delete: { [weak self] in
            self?.regexListItems.removeAll(where: { $0.id == id })
        })
    }

    private func editRegex(id: UUID) {
        guard let regex = regexListItems.first(where: { $0.id == id })?.regex else {
            log(log: "Regex item (id = \(id) should be existed", type: .error)
            return
        }
        coordinator.editRegex(regex) { [weak self] regex in
            guard let self else { return }
            if let index = regexListItems.firstIndex(where: { $0.id == id }) {
                var item = regexListItems.remove(at: index)
                item.regex = regex
                regexListItems.insert(item, at: index)
            }
        }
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
