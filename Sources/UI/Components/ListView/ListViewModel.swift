import SwiftUI
import CoreData

protocol ListItem: Identifiable {
    var title: String { get }
    var systemImage: String? { get }
    var tap: () -> Void { get }
    var delete: (() -> Void)? { get }
    var edit: (() -> Void)? { get }
}

extension ListItem {
    var systemImage: String? { nil }
}

@MainActor
protocol ListViewModel: BaseViewModel, ObservableObject {
    associatedtype Item: ListItem
    var items: [Item] { get }
    var title: String { get }

    func add()
    func fetch()
}
