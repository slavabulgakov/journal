import SwiftUI

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel
    @State private var showingOptions = false

    var body: some View {
        VStack(alignment: .leading) {
            Text(viewModel.title)
            Button(viewModel.value, action: { showingOptions = true })
                .confirmationDialog(viewModel.value, isPresented: $showingOptions) {
                ForEach(viewModel.actions, id: \.id) { action in
                    Button(action.title) {
                        viewModel.run {
                            try action.execute(values: viewModel.values.map(\.text))
                        }
                    }
                }
            }
        }.errorAlert(error: $viewModel.error)
    }
}
