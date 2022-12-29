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
        }
    }
}

final class NotesViewModel: ObservableObject {
    @Published var notes = [NoteViewModel]()
    var show: ((NoteViewModel) -> Void)?
    private let context: NSManagedObjectContext


    init(context: NSManagedObjectContext) {
        self.context = context
        let fetchRequest = NSFetchRequest<TemplateEntity>(entityName: "TemplateEntity")
        let entities = try! context.fetch(fetchRequest)
        notes = entities.map({ entity in
            NoteViewModel(context: context, entity: entity)
        })
    }

    func add() {
        let entity = TemplateEntity(context: context)
        show?(NoteViewModel(context: context, entity: entity))
    }
}

struct NoteRowView: View {
    @ObservedObject var viewModel: NoteViewModel
    let action: () -> Void

    var body: some View {
        Button(viewModel.title, action: action)
    }
}
