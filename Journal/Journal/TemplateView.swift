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

final class TemplateViewModel: ObservableObject, Identifiable, ListItem {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    var id: ObjectIdentifier
    let entity: TemplateEntity
    private let context: NSManagedObjectContext
    private let show: (TemplateViewModel) -> Void

    init(context: NSManagedObjectContext, entity: TemplateEntity, show: @escaping (TemplateViewModel) -> Void) {
        self.context = context
        self.id = entity.id
        self.title = entity.title ?? ""
        self.entity = entity
        self.show = show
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

    func action() {
        show(self)
    }
}
