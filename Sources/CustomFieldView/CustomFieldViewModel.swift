import CoreData
import Combine

final class CustomFieldViewModel: BaseViewModel {
    @Published var title: String {
        didSet {
            isSaved = entity?.name == title
        }
    }
    @Published var rightNavigationBarButton = "add scheme"
    private var isSaved = true {
        didSet {
            rightNavigationBarButton = isSaved ? "add scheme" : "save"
        }
    }
    private var entity: CustomFieldEntity?
    private let context: NSManagedObjectContext
    let selectScheme: () -> AnyPublisher<SchemeListItem, Never>
    let editScheme: (SchemeListItem) -> Void
    @Published var schemes = [SchemeListItem]()
    private var cancellable: AnyCancellable?

    init(context: NSManagedObjectContext, entity: CustomFieldEntity?, selectScheme: @escaping () -> AnyPublisher<SchemeListItem, Never>, editScheme: @escaping (SchemeListItem) -> Void) {
        title = entity?.name ?? ""
        self.entity = entity
        self.context = context
        self.selectScheme = selectScheme
        self.editScheme = editScheme
    }

    private func save() {
        run {
            if title.isEmpty {
                throw "Title cannot be empty"
            }
            let entity = entity ?? CustomFieldEntity(context: context)
            entity.name = title
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            isSaved = true
        }
    }

    func fetch() {
        schemes = entity?.schemes?.compactMap({ $0 as? SchemeEntity }).map(SchemeListItem.init) ?? []
    }

    func rightNavigationBarButtonTap() {
        if isSaved {
            cancellable = selectScheme().sink(receiveValue: { schemeViewModel in
                let entity = self.entity ?? CustomFieldEntity(context: self.context)
                entity.addToSchemes(schemeViewModel.entity)
                self.entity = entity
                self.fetch()
                self.isSaved = false
            })
        } else {
            save()
        }
    }
}
