import SwiftUI
import CoreData

struct EditCustomFieldView: View {
    @ObservedObject var viewModel: CustomFieldViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            Button("add", action: viewModel.showSchemes!)
            Button("save", action: viewModel.save)
            List(viewModel.schemes, rowContent: { vm in
                Text(vm.title)
            })
        }
    }
}

final class SchemeViewModel: ObservableObject, Identifiable, ListItem {
    let entity: SchemeEntity?
    private let context: NSManagedObjectContext
    var id: String { entity!.name! }
    var title: String
    var url: String
    var show: (SchemeViewModel) -> Void

    init(context: NSManagedObjectContext, entity: SchemeEntity?, show: @escaping (SchemeViewModel) -> Void) {
        self.context = context
        self.entity = entity
        self.show = show
        title = entity?.name ?? ""
        url = entity?.url ?? ""
    }

    func tap() {
        show(self)
    }

    func save() {
        let entity: SchemeEntity = self.entity ?? SchemeEntity(context: context)
        entity.name = title
        entity.url = url
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
        }
    }
}
