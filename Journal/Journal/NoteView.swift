import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            Button("add", action: viewModel.add)
            Button("save", action: viewModel.save)
            Button("load", action: viewModel.load)
            List(viewModel.fields, rowContent: FieldView.init)
        }
    }
}

final class NoteViewModel: ObservableObject {
    @Published var fields = [FieldViewModel]()
    @Published var title = ""
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: ""))
    }

    func save() {
        let data = try! JSONEncoder().encode(fields)
        let record = RecordEntity(context: context)
        record.created = Date()
        record.data = data
        record.title = title
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
        }
    }

    func load() {
        let request = NSFetchRequest<RecordEntity>(entityName: "RecordEntity")
        do {
            let entities = try context.fetch(request)
            let entity = entities.first!
            title = entity.title!
            fields = try JSONDecoder().decode([FieldViewModel].self, from: entity.data!)
        } catch {
            assertionFailure()
        }
    }
}
