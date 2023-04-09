import CoreData
import Combine

final class CustomFieldViewModel: BaseViewModel {
    let selectScheme: () -> AnyPublisher<SchemeListItem, Never>
    let editScheme: (SchemeListItem) -> Void
    @Published var schemes = [SchemeListItem]()
    @Published var title: String {
        didSet {
            isSaved = entity?.name == title || title.isEmpty
        }
    }
    @Published var rightNavigationBarButton = "add scheme"
    private let context: NSManagedObjectContext
    private var isSaved = true {
        didSet {
            rightNavigationBarButton = isSaved ? "add scheme" : "save"
        }
    }
    private var entity: CustomFieldEntity?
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
            for scheme in schemes {
                entity.addToSchemes(scheme.entity)
            }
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
                if !self.schemes.contains(where: { $0.id == schemeViewModel.id }) {
                    self.schemes.append(SchemeListItem(entity: schemeViewModel.entity))
                    self.isSaved = false
                }
            })
        } else {
            save()
        }
    }
}
