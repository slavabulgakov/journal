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
                Section {
                    Button("add scheme", action: viewModel.addScheme)
                }
            }
        }
        .onAppear(perform: viewModel.fetch)
        .toolbar(content: {
            if !viewModel.isSaved {
                Button("save", action: viewModel.saveButtonTap)
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}

final class SchemeListItem: ListItem, Hashable {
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

    static func == (lhs: SchemeListItem, rhs: SchemeListItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
