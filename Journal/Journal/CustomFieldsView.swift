import SwiftUI
import CoreData

struct CustomFieldsView: View {
    @ObservedObject var viewModel: CustomFieldsViewModel

    var body: some View {
        Text("FieldsView")
    }
}

final class CustomFieldsViewModel: ObservableObject {
    @Published var fields = [CustomFieldEntity]()
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func add() {
        let entity = TemplateEntity(context: context)
//        showTemplate?(TemplateViewModel(context: context, entity: entity))
    }

    func fetch() {
        let fetchRequest = NSFetchRequest<CustomFieldEntity>(entityName: "FieldEntity")
        let entities = try! context.fetch(fetchRequest)
        fields = entities
    }
}

//final class CustomFieldViewModel: ObservableObject {
//    @Published var title: String
//
//    init(context: NSManagedObjectContext, field: )
//}
