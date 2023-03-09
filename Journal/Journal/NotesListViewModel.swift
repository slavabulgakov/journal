import SwiftUI
import CoreData

final class NotesListViewModel: ListViewModel {
    @Published var items = [NoteViewModel]()
    var show: ((NoteViewModel) -> Void)
    var isAddButtonVisible: Bool { true }
    var title: String = "NotesListViewModel"
    private let context: NSManagedObjectContext
    private let templateListItemViewModel: TemplateListItemViewModel

    init(context: NSManagedObjectContext, templateListItemViewModel: TemplateListItemViewModel, show: @escaping ((NoteViewModel) -> Void)) {
        self.context = context
        self.templateListItemViewModel = templateListItemViewModel
        self.show = show
    }

    func add() {
        show(NoteViewModel.add(context: context, templateListItemViewModel: templateListItemViewModel))
    }

    func fetch() {
        let x = templateListItemViewModel.entity.notes?.compactMap({ $0 as? NoteEntity
        }) ?? []
        items = x.map({ entity in
            NoteViewModel(context: context, entity: entity, templateListItemViewModel: templateListItemViewModel, editing: false)
        })
    }

    func tap(item: NoteViewModel) {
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
