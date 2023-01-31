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
        show?(NoteViewModel.add(context: context, templateEntity: templateViewModel.entity))
    }

    func fetch() {
        let x = templateViewModel.entity.notes?.compactMap({ $0 as? NoteEntity
        }) ?? []
        notes = x.map({ entity in
            NoteViewModel(context: context, entity: entity, templateEntity: templateViewModel.entity)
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
