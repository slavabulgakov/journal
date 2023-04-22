import CoreData
import Combine

final class CustomFieldViewModel: BaseViewModel {
    let selectScheme: () -> AnyPublisher<SchemeListItem, Never>
    let selectItem: (CustomFieldsListItem) -> Void
    let back: () -> Void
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
    private let context: NSManagedObjectContext
    private let editScheme: (SchemeListItem) -> AnyPublisher<Void, Never>
    private var entity: CustomFieldEntity?
    private var cancellable: AnyCancellable?
    private var savedTitle: String {
        entity?.name ?? ""
    }
    private var savedSchemes: [SchemeListItem] {
        entity?.schemes?.compactMap({ $0 as? SchemeEntity }).map(SchemeListItem.init) ?? []
    }

    init(context: NSManagedObjectContext,
         item: CustomFieldsListItem?,
         selectScheme: @escaping () -> AnyPublisher<SchemeListItem, Never>,
         editScheme: @escaping (SchemeListItem) -> AnyPublisher<Void, Never>,
         back: @escaping () -> Void,
         selectItem: @escaping (CustomFieldsListItem) -> Void) {
        title = item?.entity.name ?? ""
        self.entity = item?.entity
        self.context = context
        self.selectScheme = selectScheme
        self.editScheme = editScheme
        self.back = back
        self.selectItem = selectItem
    }

    func fetch() {
        schemes = savedSchemes
    }

    func saveButtonTap() {
        run {
            if title.isEmpty {
                throw "Title cannot be empty"
            }
            let entity = entity ?? CustomFieldEntity(context: context)
            entity.name = title
            entity.removeFromSchemes(entity.schemes ?? [])
            for scheme in schemes {
                entity.addToSchemes(scheme.entity)
            }
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            checkIsSaved()
            selectItem(CustomFieldsListItem(entity: entity))
            back()
        }
    }

    func addScheme() {
        cancellable = selectScheme().sink(receiveValue: { schemeViewModel in
            if !self.schemes.contains(where: { $0.id == schemeViewModel.id }) {
                self.schemes.append(SchemeListItem(entity: schemeViewModel.entity))
            }
        })
    }

    private func checkIsSaved() {
        isSaved = (savedTitle == title && Set(schemes) == Set(savedSchemes)) || title.isEmpty
    }

    func deleteScheme(item: SchemeListItem) {
        schemes.removeAll(where: { $0 == item })
    }

    func edit(item: SchemeListItem) {
        cancellable = editScheme(item).sink { [weak self] in
            self?.fetch()
        }
    }
}
