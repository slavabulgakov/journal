import SwiftUI

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel

    var body: some View {
        Group {
            HStack {
                Button(action: viewModel.executeDefaultAction) {
                    VStack(alignment: .leading) {
                        Text(viewModel.title)
                            .foregroundStyle(viewModel.titleColor)
                            .font(.subheadline)
                        Text(viewModel.headline)
                            .foregroundStyle(viewModel.headlineColor)
                            .font(.headline)
                            .lineLimit(1)
                    }
                }
                Spacer()
                Button(action: {
                    viewModel.showingOptions = true
                }) {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                        .foregroundStyle(viewModel.actionsButtonColor)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("More actions")
                .buttonStyle(.plain)
                .confirmationDialog(viewModel.value, isPresented: $viewModel.showingOptions) {
                    ForEach(viewModel.actions, id: \.id) { action in
                        Button(action.title) {
                            viewModel.execute(action)
                        }
                    }
                }
            }
        }
        .disabled(viewModel.isDisabled)
        .listRowBackground(viewModel.backgroundColor)
        .errorAlert(error: $viewModel.error)
    }
}
