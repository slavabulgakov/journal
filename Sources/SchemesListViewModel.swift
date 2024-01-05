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
    var context: NSManagedObjectContext { coreData.viewContext }
    private let action: (Action) -> AnyPublisher<Void, Never>
    private let isEditShown: Bool
    private let coreData: CoreData
    private var cancellable: AnyCancellable?
    private var dataSource: DataSource<SchemeEntity, SchemeListItem>

    init(coreData: CoreData, isEditShown: Bool, action: @escaping (Action) -> AnyPublisher<Void, Never>) {
        self.coreData = coreData
        self.action = action
        self.isEditShown = isEditShown
        dataSource = DataSource(context: coreData.viewContext, fetchRequest: SchemeEntity.makeSortedUndeletedFetchRequest(), map: {
            SchemeListItem(entity: $0, canEdit: isEditShown)
        })
        super.init()
        dataSource.$items.assign(to: &$items)
    }

    func add() {
        cancellable = action(.add).sink { [weak self] in
            self?.fetch()
        }
    }

    func fetch() {
        run {
            try dataSource.fetch()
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
