import SwiftUI
import CoreData

struct CustomFieldView: View {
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
