import CoreData
import SwiftUI

enum ListViewSwipeAction<Model: NSManagedObject> {
    case none
    case onlyDelete
    case action(title: LocalizedStringKey, tintColor: Color, systemImage: String, action: (Model) -> Void)
}
