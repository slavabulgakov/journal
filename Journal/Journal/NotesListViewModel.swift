import SwiftUI
import CoreData

final class NotesListViewModel: ListViewModel {
    @Published var items = [NoteListItem]()
    var show: ((NoteListItem) -> Void)
    var onAdd: (() -> Void)
    var isAddButtonVisible: Bool { true }
    var title: String = "NotesListViewModel"
    private let context: NSManagedObjectContext
    private let templateListItemViewModel: TemplateListItemViewModel

    init(context: NSManagedObjectContext, templateListItemViewModel: TemplateListItemViewModel, show: @escaping ((NoteListItem) -> Void), onAdd: @escaping (() -> Void)) {
        self.context = context
        self.templateListItemViewModel = templateListItemViewModel
        self.show = show
        self.onAdd = onAdd
    }

    func add() {
        onAdd()
    }

    func fetch() {
        let x = templateListItemViewModel.entity.notes?.compactMap({ $0 as? NoteEntity
        }) ?? []
        items = x.map(NoteListItem.init)
    }

    func tap(item: NoteListItem) {
        show(item)
    }
}

struct NoteRowView: View {
    @ObservedObject var viewModel: NoteViewModel
    let action: () -> Void

    var body: some View {
        Button(viewModel.title, action: action)
    }
}

final class NoteListItem: ObservableObject, ListItem {
    let title: String
    let id: NSManagedObjectID
    let entity: NoteEntity

    init(entity: NoteEntity) {
        self.entity = entity
        title = entity.title ?? ""
        id = entity.objectID
    }
}
