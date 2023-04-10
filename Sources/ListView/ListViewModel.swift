import SwiftUI
import CoreData

protocol ListItem: Identifiable {
    associatedtype T: NSManagedObject
    var title: String { get }
    var entity: T { get }
    var canDelete: Bool { get }
    var canEdit: Bool { get }
}

protocol ListViewModel: ObservableObject {
    associatedtype Item: ListItem
    var items: [Item] { get }
    var title: String { get }
    var context: NSManagedObjectContext { get }
    var isFolderList: Bool { get }
    func add()
    func fetch() throws
    func tap(item: Item)
    func edit(item: Item)
}

extension ListViewModel {
    var isFolderList: Bool { false }
    
    func delete(item: Item) throws {
        context.delete(item.entity)
        if context.hasChanges {
            try context.save()
            try fetch()
        }
    }
}

final class UnderlyingListViewModel<VM: ListViewModel>: BaseViewModel {
    var viewModel: VM

    init(_ viewModel: VM) {
        self.viewModel = viewModel
    }

    func fetch() {
        run {
            try viewModel.fetch()
        }
    }

    func delete(item: VM.Item) {
        run {
            try viewModel.delete(item: item)
        }
    }
}
