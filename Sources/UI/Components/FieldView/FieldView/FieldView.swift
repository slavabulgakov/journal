import SwiftUI

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel

    var body: some View {
        Group {
            if viewModel.isRunningDefaultAction {
                RunningRowContentView(viewModel: viewModel)
            } else {
                RowContentView(viewModel: viewModel)
            }
        }
        .disabled(viewModel.isDisabled)
        .listRowBackground(viewModel.isRunningDefaultAction ? Color.indigo : nil)
        .errorAlert(error: $viewModel.error)
    }

    struct RowContentView: View {
        var viewModel: FieldViewModel
        
        var body: some View {
            HStack {
                Button(action: viewModel.executeDefaultAction) {
                    VStack(alignment: .leading) {
                        Text(viewModel.value)
                            .foregroundStyle(Color(.label))
                            .font(.headline)
                        Text(viewModel.title)
                            .foregroundStyle(Color(.secondaryLabel))
                            .font(.subheadline)
                    }
                }
                Spacer()
                Menu {
                    ForEach(viewModel.actions, id: \.id) { action in
                        Button(action.title) {
                            viewModel.execute(action)
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .frame(width: 40, height: 40, alignment: .center)
                }
            }
        }
    }

    struct RunningRowContentView: View {
        var viewModel: FieldViewModel

        var body: some View {
            VStack(alignment: .leading) {
                Text(viewModel.value)
                    .foregroundStyle(Color(.white))
                    .font(.headline)
                Text(viewModel.runningDefaultActionTitle)
                    .foregroundStyle(Color(.white))
                    .font(.subheadline)
            }
        }
    }
}
