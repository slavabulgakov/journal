import SwiftUI
import CoreData

struct TemplateView: View {
    @ObservedObject var viewModel: TemplateViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            Button("add", action: viewModel.add)
            Button("save", action: viewModel.save)
            List(viewModel.fields, rowContent: FieldView.init)
        }.onAppear(perform: viewModel.loadFields)
    }
}

final class TemplateViewModel: ObservableObject, Identifiable {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    var id: ObjectIdentifier
    var notes: [NoteEntity] {
        entity.notes?.compactMap({ $0 as? NoteEntity }) ?? []
    }
    var data: Data? {
        entity.data
    }
    private let context: NSManagedObjectContext
    let entity: TemplateEntity

    init(context: NSManagedObjectContext, entity: TemplateEntity) {
        self.context = context
        self.id = entity.id
        self.title = entity.title ?? ""
        self.entity = entity
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: ""))
    }

    func save() {
        let data = try! JSONEncoder().encode(fields)
        entity.created = Date()
        entity.data = data 
        entity.title = title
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
        fields = try! JSONDecoder().decode([FieldViewModel].self, from: data)
    }
}
