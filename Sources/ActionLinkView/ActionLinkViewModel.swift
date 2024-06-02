import CoreData
import UIKit
import Combine

final class ActionLinkViewModel: BaseViewModel, EntityListener {
    let isEditMode: Bool
    private let onAdded: (ActionLink) -> Void
    @Published var schemes = [Scheme]() {
        didSet {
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
                    coordinator.editScheme(entity).sink { [weak self] in
                        self?.fetch()
                    }.store(in: &cancellables)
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
    private let coordinator: ActionLinkViewCoordinator
    private let context: NSManagedObjectContext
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
    private var savedKeyboards: [UIKeyboardType] {
        entity?.keyboards ?? []
    }

    init(coreData: CoreData,
         actionLink: ActionLink?,
         isEditMode: Bool,
         coordinator: ActionLinkViewCoordinator,
         onAdded: @escaping (ActionLink) -> Void
    ) {
        title = actionLink?.name ?? ""
        context = coreData.viewContext
        self.entity = actionLink
        self.isEditMode = isEditMode
        self.coordinator = coordinator
        self.onAdded = onAdded
        if let entity = entity {
            let fetchRequest = Scheme.makeDefaultFetchRequest(format: "ANY actionLinks.id == %@", args: entity.id as CVarArg)
            dataSource = DataSource(coreData.viewContext, fetchRequest: fetchRequest)
        }
        keyboardPickers = entity?.keyboards.enumerated().map(KeyboardPickerViewModel.init) ?? []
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
            self.keyboardPickers = (0 ..< schemes.maxNodesCount).map({
                self.keyboardPickers[safe: $0] ?? KeyboardPickerViewModel(valueNumber: $0, keyboard: .default)
            })
        }).store(in: &cancellables)
    }

    func fetch() {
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
            entity.keyboards = keyboardPickers.map(\.keyboard)
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            checkIsSaved()
            onAdded(entity)
        }
    }

    @MainActor 
    func cancel() {
        coordinator.dismiss()
    }

    @MainActor 
    func addScheme() {
        coordinator.selectScheme().sink(receiveValue: { scheme in
            if !self.schemes.contains(where: { $0.id == scheme.id }) {
                self.schemes.append(scheme)
            }
        }).store(in: &cancellables)
    }

    private func checkIsSaved() {
        isSaved = (savedTitle == title && Set(schemes.map(\.id)) == Set(savedSchemes.map(\.id)) && keyboardPickers.map(\.keyboard) == savedKeyboards) || title.isEmpty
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
}
