import SwiftUI
import CoreData

protocol ListItem: ObservableObject, Identifiable {
    associatedtype T: NSManagedObject
    var title: String { get }
    var entity: T { get }
    var canDelete: Bool { get }
    var canEdit: Bool { get }
}

@MainActor
protocol ListViewModel: BaseViewModel, ObservableObject {
    associatedtype Item: ListItem
    var items: [Item] { get }
    var title: String { get }
    var context: NSManagedObjectContext { get }
    var isFolderList: Bool { get }

    @MainActor
    func add()

    @MainActor
    func fetch()
    
    @MainActor
    func tap(item: Item)

    @MainActor
    func edit(item: Item)

    @MainActor
    func delete(item: Item)
}

extension ListViewModel {
    var isFolderList: Bool { false }
    
    func delete(item: Item) {
        run {
            context.delete(item.entity)
            if context.hasChanges {
                try context.save()
                fetch()
            }
        }
    }
}
