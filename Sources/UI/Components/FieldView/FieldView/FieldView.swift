import SwiftUI

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel
    @State private var showingOptions = false

    var body: some View {
        VStack(alignment: .leading) {
            Text(viewModel.title)
            Button(action: { showingOptions = true }) {
                Text(viewModel.value)
            }
            .disabled(viewModel.isDisabled)
            .confirmationDialog(viewModel.value, isPresented: $showingOptions) {
                ForEach(viewModel.actions, id: \.id) { action in
                    Button(action.title) {
                        viewModel.run { () throws(JournalError) in
                            try action.execute()
                        }
                    }
                }
            }
        }
        .errorAlert(error: $viewModel.error)
    }
}
