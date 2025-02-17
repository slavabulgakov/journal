#if DEBUG
import SwiftUI
import CoreData

final class DebugDuplicationViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    var swipeAction: ListViewSwipeAction<ActionLink>?
    var title: String = ""
    var header: ListViewHeader?

    init(_ context: NSManagedObjectContext) {
        self.context = context
        super.init()
    }
    
    func generate() {
        var schemes = [ActionLink.Scheme]()
        var actionLinks = [ActionLink]()
        let max = 20
        let count = "\(max)".count
        for index in 0 ..< max {
            let zeros = (0 ..< (count - "\(index)".count)).map({ _ in "0" }).joined()
            let title = "\(zeros)\(index)"
            let scheme = ActionLink.Scheme(name: title, urlPattern: title)
            schemes.append(scheme)
            
            let actionLink = ActionLink.insert(into: context)
            actionLink.title = title
            actionLinks.append(actionLink)
        }
        for actionLink in actionLinks {
            schemes.shuffled().prefix(5).forEach(actionLink.insert)
        }
        if context.hasChanges {
            run { () throws(JournalError) in
                try context.journal.save()
            }
        }
    }

    func tap(_ model: ActionLink) {}

    func delete(_ model: ActionLink) {}

    func makeFetchRequest() -> NSFetchRequest<ActionLink> {
        ActionLink.makeDefaultFetchRequest()
    }
}
#endif
