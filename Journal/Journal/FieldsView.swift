import SwiftUI
import CoreData

struct FieldsView: View {
    @ObservedObject var viewModel: FieldsViewModel

    var body: some View {
        Text("FieldsView")
    }
}

final class FieldsViewModel: ObservableObject {
    @Published var fields = [FieldEntity]()
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func add() {
        let entity = TemplateEntity(context: context)
//        showTemplate?(TemplateViewModel(context: context, entity: entity))
    }

    func fetch() {
        let fetchRequest = NSFetchRequest<FieldEntity>(entityName: "FieldEntity")
        let entities = try! context.fetch(fetchRequest)
        fields = entities
    }
}
