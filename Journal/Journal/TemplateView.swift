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
    private(set) var id: ID
    private(set) var entity: TemplateEntity?
    private let context: NSManagedObjectContext
    var data: Data {
        try! JSONEncoder().encode(fields.map(FieldDTO.init))
    }

    init(context: NSManagedObjectContext, entity: TemplateEntity?) {
        self.context = context
        id = ID(entity)
        title = entity?.title ?? ""
        self.entity = entity
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: "", context: context))
    }

    func save() {
        let entity = self.entity ?? TemplateEntity(context: context)
        entity.created = Date()
        entity.data = data 
        entity.title = title
        self.entity = entity
        id = .objectID(entity.objectID)
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
        }
    }

    func loadFields() {
        guard let data = entity?.data else { return }
        fields = (try! JSONDecoder().decode([FieldDTO].self, from: data)).map({ FieldViewModel(field: $0, context: context) })
    }
}
