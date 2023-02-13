import SwiftUI

struct EditCustomFieldView: View {
    @ObservedObject var viewModel: CustomFieldViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            Button("add", action: viewModel.showSchemes!)
            List(viewModel.schemes, rowContent: { vm in
                Text(vm.title)
            })
        }
    }
}

final class SchemeViewModel: ObservableObject, Identifiable, ListItem {
    private let entity: SchemeEntity
    var id: String { entity.name! }
    var title: String { entity.name! }

    init(entity: SchemeEntity) {
        self.entity = entity
    }

    func tap() {
    }
}
