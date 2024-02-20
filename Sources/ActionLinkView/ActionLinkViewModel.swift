import CoreData
import Combine

final class ActionLinkViewModel: BaseViewModel, EntityListener {
    let isEditMode: Bool
    let selectScheme: () -> AnyPublisher<SchemeListItem, Never>
    let onAdded: (ActionLinksListItem) -> Void
    let dismiss: (@escaping () -> Void) -> Void
    @Published var schemes = [SchemeListItem]() {
        didSet {
            checkIsSaved()
        }
    }
    @Published var title: String {
        didSet {
            checkIsSaved()
        }
    }
    @Published var isSaved = true
    @Published var keyboards: [KeyboardListItem]
    private let coreData: CoreData
    private let editScheme: (SchemeListItem) -> AnyPublisher<Void, Never>
    private var context: NSManagedObjectContext { coreData.viewContext }
    private var entity: ActionLink?
    private var cancellables = [AnyCancellable]()
    private var dataSource: DataSource<Scheme, SchemeListItem>?
    private var savedSchemes = [SchemeListItem]() {
        didSet {
            checkIsSaved()
        }
    }
    private var savedTitle: String {
        entity?.name ?? ""
    }

    init(coreData: CoreData,
         item: ActionLinksListItem?,
         isEditMode: Bool,
         selectScheme: @escaping () -> AnyPublisher<SchemeListItem, Never>,
         editScheme: @escaping (SchemeListItem) -> AnyPublisher<Void, Never>,
         dismiss: @escaping (@escaping () -> Void) -> Void,
         onAdded: @escaping (ActionLinksListItem) -> Void) {
        title = item?.entity.name ?? ""
        self.entity = item?.entity
        self.isEditMode = isEditMode
        self.coreData = coreData
        self.selectScheme = selectScheme
        self.editScheme = editScheme
        self.dismiss = dismiss
        self.onAdded = onAdded
        if let entity = entity {
            let fetchRequest = Scheme.makeSortedUndeletedFetchRequest(format: "ANY actionLinks.id == %@", args: entity.id as CVarArg)
            dataSource = DataSource(context: coreData.viewContext, fetchRequest: fetchRequest, map: SchemeListItem.init)
        }
        var keyboards = [KeyboardListItem]()
        if let entity = item?.entity {
            for index in 0 ..< entity.maxNodesCount {
                let key = entity.keyboards[index] ?? .default
                let item = KeyboardListItem(keyboard: key, id: index)
                keyboards.append(item)
            }
        }
        self.keyboards = keyboards
        super.init()
        coreData.add(listener: self).store(in: &cancellables)
        dataSource?.$items.sink(receiveValue: { [weak self] items in
            guard let self = self else { return }
            self.schemes = items
            self.savedSchemes = items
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
                entity.insert(scheme.entity)
            }
            entity.keyboards = Dictionary(uniqueKeysWithValues: keyboards.enumerated().filter({ $0.element.keyboard != .default }).compactMap({ ($0.offset, $0.element.keyboard) }))
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            checkIsSaved()
            onAdded(ActionLinksListItem(entity: entity))
        }
    }

    func cancel() {
        dismiss({})
    }

    func addScheme() {
        selectScheme().sink(receiveValue: { schemeViewModel in
            if !self.schemes.contains(where: { $0.id == schemeViewModel.id }) {
                self.schemes.append(SchemeListItem(entity: schemeViewModel.entity))
            }
        }).store(in: &cancellables)
    }

    private func checkIsSaved() {
        isSaved = (savedTitle == title && Set(schemes) == Set(savedSchemes)) || title.isEmpty
    }

    func deleteScheme(item: SchemeListItem) {
        schemes.removeAll(where: { $0 == item })
    }

    func edit(item: SchemeListItem) {
        editScheme(item).sink { [weak self] in
            self?.fetch()
        }.store(in: &cancellables)
    }
    
    func updated(_ entity: ActionLink) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.name
        log(log: "entity.name: \(entity.name)")
    }
    
    func deleted(_ entity: ActionLink) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
