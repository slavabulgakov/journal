import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        VStack {
            Button("add", action: viewModel.add)
            Button("save", action: viewModel.save)
            List(viewModel.fields, rowContent: FieldView.init)
        }
    }
}

final class NoteViewModel: ObservableObject {
    @Published var fields = [FieldViewModel]()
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
    }
}
