import SwiftUI
import CoreData

final class CustomFieldsListViewModel: ListViewModel {
    @Published var items = [CustomFieldViewModel]()
    var isAddButtonVisible: Bool { true }
    var show: (CustomFieldViewModel) -> Void
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldViewModel) -> Void) {
        self.context = context
        self.show = show
    }

    func add() {
        show(CustomFieldViewModel(entity: CustomFieldEntity(context: context)))
    }

    func fetch() {
        let fetchRequest = CustomFieldEntity.fetchRequest()
        let entities = try! context.fetch(fetchRequest)
        items = entities.map(CustomFieldViewModel.init)
    }
}

final class CustomFieldViewModel: ObservableObject, Identifiable, ListItem {
    @Published var title: String
    var showSchemes: (() -> Void)?
    private let entity: CustomFieldEntity
    var id: String {
        title
    }
    var schemes: [SchemeViewModel] {
        entity.schemes?.compactMap({ $0 as? SchemeEntity }).map(SchemeViewModel.init) ?? []
    }

    init(entity: CustomFieldEntity) {
        title = entity.name ?? ""
        self.entity = entity
    }

    func tap() {
    }
}
