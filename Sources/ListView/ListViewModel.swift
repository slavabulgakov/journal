import SwiftUI
import CoreData

protocol ListItem: ObservableObject, Identifiable {
    associatedtype T: NSManagedObject
    var title: String { get }
    var entity: T { get }
    var canDelete: Bool { get }
    var canEdit: Bool { get }
}

protocol ListViewModel: ObservableObject where Self: BaseViewModel {
    associatedtype Item: ListItem
    var items: [Item] { get }
    var title: String { get }
    var context: NSManagedObjectContext { get }
    var isFolderList: Bool { get }
    func add()
    func fetch()
    func tap(item: Item)
    func edit(item: Item)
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
