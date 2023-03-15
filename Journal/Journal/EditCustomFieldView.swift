import SwiftUI
import CoreData

struct EditCustomFieldView: View {
    @ObservedObject var viewModel: CustomFieldViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            Button("add scheme", action: viewModel.addScheme)
            Button("save", action: viewModel.save)
            List(viewModel.schemes, rowContent: { vm in
                Button(vm.title, action: { viewModel.editScheme(vm) })
            })
        }.onAppear(perform: viewModel.fetch)
    }
}

final class SchemeViewModel: ObservableObject {
    let entity: SchemeEntity?
    private let context: NSManagedObjectContext
    var id: NSManagedObjectID { entity!.objectID }
    var title: String
    var url: String

    init(context: NSManagedObjectContext, entity: SchemeEntity?) {
        self.context = context
        self.entity = entity
        title = entity?.name ?? ""
        url = entity?.url ?? ""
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

final class SchemeListItem: ListItem {
    let title: String
    let id: NSManagedObjectID
    let entity: SchemeEntity

    init(entity: SchemeEntity) {
        self.entity = entity
        title = entity.name ?? ""
        id = entity.objectID
    }
}
