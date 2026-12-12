import SwiftUI

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel

    var body: some View {
        HStack {
            if viewModel.shouldShowMap {
                Button(action: viewModel.executeDefaultAction) {
                    VStack(alignment: .leading) {
                        Text(viewModel.title)
                            .foregroundStyle(viewModel.titleColor)
                            .font(.subheadline)
                        MapSnapshotView { size, scale, isDark in
                            try await viewModel.mapSnapshot(size: size, scale: scale, isDark: isDark)
                        }
                    }
                }
            } else {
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
            }
            Spacer()
            Menu {
                if viewModel.actions.isEmpty {
                    Text("Loading...")
                        .onAppear(perform: viewModel.loadActions)
                } else {
                    ForEach(viewModel.actions, id: \.id) { action in
                        if viewModel.actions.count > 1, viewModel.actions.last?.id == action.id {
                            Divider()
                        }
                        Button(action.title, systemImage: action.icon) {
                            viewModel.execute(action)
                        }
                    }
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
                    .foregroundStyle(viewModel.actionsButtonColor)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("More actions")
        }
        .disabled(viewModel.isDisabled)
        .listRowBackground(viewModel.backgroundColor)
        .alert(error: $viewModel.error) {}
    }
}
