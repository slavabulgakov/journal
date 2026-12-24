import SwiftUI

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel

    var body: some View {
        HStack {
            Button(action: viewModel.executeDefaultAction) {
                VStack(alignment: .leading) {
                    Text(viewModel.title)
                        .foregroundStyle(viewModel.titleColor)
                        .font(.subheadline)
                    Text(viewModel.value)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(Color(.label))
                        .font(.subheadline)
                        .overlay {
                            if viewModel.isExecutingDefaultAction {
                                Text(viewModel.executingActionTitle)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                                    .background(Color.accentColor)
                            }
                        }
                }
            }
            Spacer()
            FieldActionsMenu(viewModel: viewModel)
        }
        .disabled(viewModel.isDisabled)
        .listRowBackground(viewModel.backgroundColor)
        .alert(error: $viewModel.error) {}
    }
}
