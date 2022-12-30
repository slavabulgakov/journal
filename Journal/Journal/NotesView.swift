import SwiftUI
import CoreData

struct NotesView: View {
    @ObservedObject var viewModel: NotesViewModel

    var body: some View {
        VStack {
            Button("add", action: viewModel.add)
            List(viewModel.notes, rowContent: { vm in
                NoteRowView(viewModel: vm, action: {
                    viewModel.show?(vm)
                })
            })
        }.onAppear(perform: viewModel.fetch)
    }
}

final class NotesViewModel: ObservableObject {
    @Published var notes = [NoteViewModel]()
    var show: ((NoteViewModel) -> Void)?
    private let context: NSManagedObjectContext
    private let templateViewModel: TemplateViewModel

    init(context: NSManagedObjectContext, templateViewModel: TemplateViewModel) {
        self.context = context
        self.templateViewModel = templateViewModel
    }

    func add() {
        let entity = NoteEntity(context: context)
        entity.data = templateViewModel.data
        entity.template = templateViewModel.entity
        show?(NoteViewModel(context: context, entity: entity))
    }

    func fetch() {
        notes = templateViewModel.notes.map({ entity in
            NoteViewModel(context: context, entity: entity)
        })
    }
}

struct NoteRowView: View {
    @ObservedObject var viewModel: NoteViewModel
    let action: () -> Void

    var body: some View {
        Button(viewModel.title, action: action)
    }
}
