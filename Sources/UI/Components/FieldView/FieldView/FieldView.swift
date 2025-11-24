import SwiftUI

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel

    var body: some View {
        VStack(alignment: .leading) {
            Text(viewModel.title)
            Button(action: { viewModel.showingOptions = true }) {
                Text(viewModel.value)
            }
            .disabled(viewModel.isDisabled)
            .confirmationDialog(viewModel.value, isPresented: $viewModel.showingOptions) {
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
