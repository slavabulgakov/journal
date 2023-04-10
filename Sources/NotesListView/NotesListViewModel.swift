import SwiftUI
import CoreData

final class NotesListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    @Published var items = [NoteListItem]()
    var show: ((NoteListItem?) -> Void)
    var title: String = "NotesListViewModel"
    private let templateListItem: TemplateListItem

    init(context: NSManagedObjectContext, templateListItem: TemplateListItem, show: @escaping ((NoteListItem?) -> Void)) {
        self.context = context
        self.templateListItem = templateListItem
        self.show = show
    }

    func add() {
        show(nil)
    }

    func fetch() {
        let x = templateListItem.entity.notes?.compactMap({ $0 as? NoteEntity
        }) ?? []
        items = x.map(NoteListItem.init)
    }

    func tap(item: NoteListItem) {
        show(item)
    }

    func edit(item: NoteListItem) {
    }
}
