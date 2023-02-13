import SwiftUI
import CoreData

final class SchemesListViewModel: ListViewModel {
    var items = [SchemeViewModel]()
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    var isAddButtonVisible: Bool { true }

    func add() {

    }

    func fetch() {
        let fetchRequest = SchemeEntity.fetchRequest()
        let entities = try! context.fetch(fetchRequest)
        items = entities.map(SchemeViewModel.init)
    }
}

