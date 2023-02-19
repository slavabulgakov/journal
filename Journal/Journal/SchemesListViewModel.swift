import SwiftUI
import CoreData

final class SchemesListViewModel: ListViewModel {
    @Published var items = [SchemeViewModel]()
    var title: String = "SchemesListViewModel"
    private let context: NSManagedObjectContext
    private let showItem: (SchemeViewModel) -> Void
    private let selectItem: (SchemeViewModel) -> Void

    init(context: NSManagedObjectContext, showItem: @escaping (SchemeViewModel) -> Void, selectItem: @escaping (SchemeViewModel) -> Void) {
        self.context = context
        self.showItem = showItem
        self.selectItem = selectItem
    }

    var isAddButtonVisible: Bool { true }

    func add() {
        showItem(SchemeViewModel(context: context, entity: nil, show: { _ in }))
    }

    func fetch() {
        let fetchRequest = SchemeEntity.fetchRequest()
        let entities = try! context.fetch(fetchRequest)
        items = entities.map({ SchemeViewModel(context: context, entity: $0, show: selectItem) })
    }
}
