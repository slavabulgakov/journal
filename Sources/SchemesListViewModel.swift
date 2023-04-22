import SwiftUI
import CoreData
import Combine

final class SchemesListViewModel: BaseViewModel, ListViewModel {
    @Published var items = [SchemeListItem]()
    var title: String = "SchemesListViewModel"
    let context: NSManagedObjectContext
    private let selectScheme: (SchemeListItem) -> Void
    private let editScheme: (SchemeListItem?) -> AnyPublisher<Void, Never>
    private var cancellable: AnyCancellable?

    init(
        context: NSManagedObjectContext,
        selectScheme: @escaping (SchemeListItem) -> Void,
        editScheme: @escaping (SchemeListItem?) -> AnyPublisher<Void, Never>
    ) {
        self.context = context
        self.selectScheme = selectScheme
        self.editScheme = editScheme
    }

    func add() {
        cancellable = editScheme(nil).sink { [weak self] in
            self?.fetch()
        }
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
        cancellable = editScheme(item).sink { [weak self] in
            self?.fetch()
        }
    }
}
