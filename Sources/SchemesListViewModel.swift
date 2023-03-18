import SwiftUI
import CoreData

final class SchemesListViewModel: ListViewModel {
    @Published var items = [SchemeListItem]()
    var title: String = "SchemesListViewModel"
    private let context: NSManagedObjectContext
    private let addScheme: () -> Void
    private let selectScheme: (SchemeListItem) -> Void

    init(context: NSManagedObjectContext, selectScheme: @escaping (SchemeListItem) -> Void, addScheme: @escaping () -> Void) {
        self.context = context
        self.selectScheme = selectScheme
        self.addScheme = addScheme
    }

    var isAddButtonVisible: Bool { true }

    func add() {
        addScheme()
    }

    func fetch() throws {
        let fetchRequest = SchemeEntity.fetchRequest()
        let entities = try context.fetch(fetchRequest)
        items = entities.map(SchemeListItem.init)
    }

    func tap(item: SchemeListItem) {
        selectScheme(item)
    }
}
