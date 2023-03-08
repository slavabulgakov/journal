import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        VStack {
            List {
                if viewModel.editing {
                    TextField("title", text: $viewModel.title)
                    ForEach(viewModel.fields, content: FieldSection.init)
                    Button("add", action: viewModel.add)
                } else {
                    ForEach(viewModel.fields, content: FieldView.init)
                }
            }
        }
        .onAppear(perform: viewModel.loadFields)
        .toolbar {
            if viewModel.editing {
                Button("save", action: viewModel.save)
            } else {
                Button("edit", action: viewModel.edit)
            }
        }
    }
}

final class NoteViewModel: ObservableObject, Identifiable, ListItem {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    @Published var editing: Bool
    var id: ObjectIdentifier
    private let context: NSManagedObjectContext
    private let entity: NoteEntity
    private let templateViewModel: TemplateViewModel

    init(context: NSManagedObjectContext, entity: NoteEntity, templateViewModel: TemplateViewModel, editing: Bool) {
        self.context = context
        self.id = entity.id
        self.entity = entity
        self.title = entity.title ?? ""
        self.templateViewModel = templateViewModel
        self.editing = editing
    }

    static func add(context: NSManagedObjectContext, templateViewModel: TemplateViewModel) -> NoteViewModel {
        let entity = NoteEntity(context: context)
        entity.data = templateViewModel.data
        return NoteViewModel(context: context, entity: entity, templateViewModel: templateViewModel, editing: true)
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: "", context: context))
    }

    func save() {
        let data = try! JSONEncoder().encode(fields.map(FieldDTO.init))
        entity.created = Date()
        entity.data = data 
        entity.title = title
        assert(templateViewModel.entity != nil)
        entity.template = templateViewModel.entity
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
        }
        editing = false
    }

    func edit() {
        editing = true
    }

    func loadFields() {
        guard let data = entity.data else { return }
        fields = (try! JSONDecoder().decode([FieldDTO].self, from: data)).map({ FieldViewModel(field: $0, context: context) })
    }
}
