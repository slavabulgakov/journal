import SwiftUI
import CoreData

final class SchemesListViewModel: ListViewModel {
    @Published var items = [SchemeViewModel]()
    var title: String = "SchemesListViewModel"
    private let context: NSManagedObjectContext
    private let editScheme: (SchemeViewModel) -> Void
    private let selectScheme: (SchemeViewModel) -> Void

    init(context: NSManagedObjectContext, editScheme: @escaping (SchemeViewModel) -> Void, selectScheme: @escaping (SchemeViewModel) -> Void) {
        self.context = context
        self.editScheme = editScheme
        self.selectScheme = selectScheme
    }

    var isAddButtonVisible: Bool { true }

    func add() {
        editScheme(SchemeViewModel(context: context, entity: nil))
    }

    func fetch() {
        let fetchRequest = SchemeEntity.fetchRequest()
        let entities = try! context.fetch(fetchRequest)
        items = entities.map({ SchemeViewModel(context: context, entity: $0) })
    }

    func tap(item: SchemeViewModel) {
        selectScheme(item)
    }
}
