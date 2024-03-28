import SwiftUI
import CoreData
import Combine

struct TemplateView: View {
    @ObservedObject var viewModel: TemplateViewModel
    @FocusState private var focused: Bool

    var body: some View {
        List {
            Section {
                TextInput("Title", text: $viewModel.title).focused($focused)
            }
            ForEach(viewModel.editFields, content: EditFieldView.init)
            Section {
                Button("Add", action: { viewModel.add() })
            }
        }
        .onAppear(perform: {
            viewModel.loadFields()
            focused = true
        })
        .navigationTitle("TemplateView")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: { viewModel.save() })
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: { viewModel.cancel() })
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}

#if DEBUG
struct TemplateView_Previews: PreviewProvider {
    static var previews: some View {
        let coordinator = TemplateViewCoordinatorMock()
        let viewModel = TemplateViewModel(
            coreData: CoreData(),
            entity: nil,
            onEdited: { _ in },
            coordinator: coordinator
        )

        NavigationView {
            TemplateView(viewModel: viewModel)
        }
    }
}
#endif
