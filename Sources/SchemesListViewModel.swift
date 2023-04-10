import SwiftUI
import CoreData

final class SchemesListViewModel: BaseViewModel, ListViewModel {
    @Published var items = [SchemeListItem]()
    var title: String = "SchemesListViewModel"
    let context: NSManagedObjectContext
    private let selectScheme: (SchemeListItem) -> Void
    private let editScheme: (SchemeListItem?) -> Void

    init(context: NSManagedObjectContext, selectScheme: @escaping (SchemeListItem) -> Void, editScheme: @escaping (SchemeListItem?) -> Void) {
        self.context = context
        self.selectScheme = selectScheme
        self.editScheme = editScheme
    }

    func add() {
        editScheme(nil)
    }

    func fetch() {
        run {
            let fetchRequest = SchemeEntity.fetchRequest()
            let entities = try context.fetch(fetchRequest)
            items = entities.map(SchemeListItem.init)
        }
    }

    func tap(item: SchemeListItem) {
        selectScheme(item)
    }

    func edit(item: SchemeListItem) {
        editScheme(item)
    }
}
