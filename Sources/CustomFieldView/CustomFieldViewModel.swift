import CoreData
import Combine

final class CustomFieldViewModel: BaseViewModel, EntityListener {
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
    private let coreData: CoreData
    private let editScheme: (SchemeListItem) -> AnyPublisher<Void, Never>
    private var context: NSManagedObjectContext { coreData.viewContext }
    private var entity: CustomFieldEntity?
    private var cancellables = [AnyCancellable]()
    private var savedTitle: String {
        entity?.name ?? ""
    }
    private var savedSchemes: [SchemeListItem] {
        entity?.orderedSchemes.map(SchemeListItem.init) ?? []
    }

    init(coreData: CoreData,
         item: CustomFieldsListItem?,
         selectScheme: @escaping () -> AnyPublisher<SchemeListItem, Never>,
         editScheme: @escaping (SchemeListItem) -> AnyPublisher<Void, Never>,
         back: @escaping () -> Void,
         selectItem: @escaping (CustomFieldsListItem) -> Void) {
        title = item?.entity.name ?? ""
        self.entity = item?.entity
        self.coreData = coreData
        self.selectScheme = selectScheme
        self.editScheme = editScheme
        self.back = back
        self.selectItem = selectItem
        super.init()
        coreData.add(listener: self).store(in: &cancellables)
    }

    func fetch() {
        schemes = savedSchemes
    }

    func saveButtonTap() {
        run {
            if title.isEmpty {
                throw "Title cannot be empty"
            }
            let entity = entity ?? CustomFieldEntity.insert(into: context)
            entity.name = title
            entity.removeAllSchemes()
            for scheme in schemes {
                entity.add(scheme.entity)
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

    func cancel() {
        back()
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
    
    func updated(_ entity: CustomFieldEntity) {
        DispatchQueue.main.async {
            self.entity = entity
            self.title = entity.name
        }
    }
    
    func deleted(_ entity: CustomFieldEntity) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
