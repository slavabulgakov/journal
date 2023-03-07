import SwiftUI
import CoreData

struct TemplateView: View {
    @ObservedObject var viewModel: TemplateViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            Button("add", action: viewModel.add)
            Button("save", action: viewModel.save)
            List(viewModel.fields, rowContent: FieldSection.init)
        }.onAppear(perform: viewModel.loadFields)
    }
}

final class TemplateViewModel: ObservableObject, Identifiable, ListItem {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    let id: NSManagedObjectID
    let entity: TemplateEntity
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, entity: TemplateEntity) {
        self.context = context
        id = entity.objectID
        self.title = entity.title ?? ""
        self.entity = entity
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: "", context: context))
    }

    func save() {
        let data = try! JSONEncoder().encode(fields.map(FieldDTO.init))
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
        fields = (try! JSONDecoder().decode([FieldDTO].self, from: data)).map({ FieldViewModel(field: $0, context: context) })
    }
}
