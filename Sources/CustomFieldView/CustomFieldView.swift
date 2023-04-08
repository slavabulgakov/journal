import SwiftUI
import CoreData

struct CustomFieldView: View {
    @ObservedObject var viewModel: CustomFieldViewModel

    var body: some View {
        VStack {
            List {
                Section {
                    TextField("title", text: $viewModel.title)
                }
                ForEach(viewModel.schemes) { vm in
                    Button(vm.title, action: { viewModel.editScheme(vm) })
                }
            }
        }
        .onAppear(perform: viewModel.fetch)
        .toolbar(content: {
            Button(viewModel.rightNavigationBarButton, action: viewModel.rightNavigationBarButtonTap)
        })
        .errorAlert(error: $viewModel.error)
    }
}

final class SchemeListItem: ListItem {
    let title: String
    let id: NSManagedObjectID
    let entity: SchemeEntity
    let canDelete = true
    let canEdit = true

    init(entity: SchemeEntity) {
        self.entity = entity
        title = entity.name ?? ""
        id = entity.objectID
    }
}
