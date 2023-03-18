import SwiftUI
import CoreData

final class NotesListViewModel: ListViewModel {
    @Published var items = [NoteListItem]()
    var show: ((NoteListItem) -> Void)
    var onAdd: (() -> Void)
    var isAddButtonVisible: Bool { true }
    var title: String = "NotesListViewModel"
    private let context: NSManagedObjectContext
    private let templateListItemViewModel: TemplateListItem

    init(context: NSManagedObjectContext, templateListItemViewModel: TemplateListItem, show: @escaping ((NoteListItem) -> Void), onAdd: @escaping (() -> Void)) {
        self.context = context
        self.templateListItemViewModel = templateListItemViewModel
        self.show = show
        self.onAdd = onAdd
    }

    func add() {
        onAdd()
    }

    func fetch() throws {
        let x = templateListItemViewModel.entity.notes?.compactMap({ $0 as? NoteEntity
        }) ?? []
        items = x.map(NoteListItem.init)
    }

    func tap(item: NoteListItem) {
        show(item)
    }
}
