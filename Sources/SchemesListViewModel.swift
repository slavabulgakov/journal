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
    private let coreData: CoreData
    private let selectScheme: ((SchemeListItem) -> Void)?
    private let coordinator: SchemePickerListViewCoordinator
    private var cancellable: AnyCancellable?
    private var dataSource: DataSource<Scheme, SchemeListItem>

    init(coreData: CoreData, coordinator: SchemePickerListViewCoordinator, selectScheme: ((SchemeListItem) -> Void)?) {
        self.coreData = coreData
        self.coordinator = coordinator
        self.selectScheme = selectScheme
        dataSource = DataSource(context: coreData.viewContext, fetchRequest: Scheme.makeSortedUndeletedFetchRequest(), map: {
            SchemeListItem(entity: $0, canEdit: selectScheme != nil)
        })
        super.init()
        dataSource.$items.assign(to: &$items)
    }

    func add() {
        cancellable = coordinator.edit(item: nil).sink { [weak self] in
            self?.fetch()
        }
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    func tap(item: SchemeListItem) {
        if let selectScheme {
            selectScheme(item)
        } else {
            edit(item: item)
        }
    }

    @MainActor
    func edit(item: SchemeListItem) {
        cancellable = coordinator.edit(item: item).sink { [weak self] in
            self?.fetch()
        }
    }
}
