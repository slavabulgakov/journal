import SwiftUI
import CoreData
import Combine

final class SchemesListViewModel: BaseViewModel, ListViewModel {
    enum Action {
        case select(SchemeListItem)
        case edit(SchemeListItem)
        case add
    }
    @Published var items = [SchemeListItem]()
    var title: String = "SchemesListViewModel"
    let context: NSManagedObjectContext
    private let action: (Action) -> AnyPublisher<Void, Never>
    private let isEditShown: Bool
    private var cancellable: AnyCancellable?

    init(context: NSManagedObjectContext, isEditShown: Bool, action: @escaping (Action) -> AnyPublisher<Void, Never>) {
        self.context = context
        self.action = action
        self.isEditShown = isEditShown
    }

    func add() {
        cancellable = action(.add).sink { [weak self] in
            self?.fetch()
        }
    }

    func fetch() {
        run {
            let fetchRequest = SchemeEntity.sortedFetchRequest
            let entities = try context.fetch(fetchRequest)
            items = entities.map({ SchemeListItem(entity: $0, canEdit: isEditShown) })
        }
    }

    func tap(item: SchemeListItem) {
        cancellable = action(.select(item)).sink { [weak self] in
            self?.fetch()
        }
    }

    func edit(item: SchemeListItem) {
        cancellable = action(.edit(item)).sink { [weak self] in
            self?.fetch()
        }
    }
}
