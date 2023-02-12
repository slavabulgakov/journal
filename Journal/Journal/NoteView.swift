import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            Button("add", action: viewModel.add)
            Button("save", action: viewModel.save)
            List(viewModel.fields, rowContent: FieldView.init)
        }.onAppear(perform: viewModel.loadFields)
    }
}

final class NoteViewModel: ObservableObject, Identifiable, ListItem {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    var id: ObjectIdentifier
    private let context: NSManagedObjectContext
    private let entity: NoteEntity
    private let templateEntity: TemplateEntity
    private let show: (NoteViewModel) -> Void

    init(context: NSManagedObjectContext, entity: NoteEntity, templateEntity: TemplateEntity, show: @escaping (NoteViewModel) -> Void) {
        self.context = context
        self.id = entity.id
        self.entity = entity
        self.title = entity.title ?? ""
        self.templateEntity = templateEntity
        self.show = show
    }

    static func add(context: NSManagedObjectContext, templateEntity: TemplateEntity, show: @escaping (NoteViewModel) -> Void) -> NoteViewModel {
        let entity = NoteEntity(context: context)
        entity.data = templateEntity.data
        return NoteViewModel(context: context, entity: entity, templateEntity: templateEntity, show: show)
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: "", context: context))
    }

    func save() {
        let data = try! JSONEncoder().encode(fields.map(FieldDTO.init))
        entity.created = Date()
        entity.data = data 
        entity.title = title
        entity.template = templateEntity
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
        }
    }

    func loadFields() {
        guard let data = entity.data else { return }
        fields = (try! JSONDecoder().decode([FieldDTO].self, from: data)).map({ FieldViewModel(field: $0, context: context) })
    }

    func action() {
        show(self)
    }
}
