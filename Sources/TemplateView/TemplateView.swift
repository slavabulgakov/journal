import SwiftUI
import CoreData
import Combine

struct TemplateView: View, TitleView {
    @ObservedObject var viewModel: TemplateViewModel
    @FocusState private var focused: Bool
    var title: String { viewModel.title }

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
#Preview {
    NavigationView {
        TemplateView(
            viewModel: TemplateViewModel(
                coreData: CoreData(),
                entity: nil,
                onEdited: { _ in },
                coordinator: TemplateViewCoordinatorMock()
            )
        )
    }
}
#endif
