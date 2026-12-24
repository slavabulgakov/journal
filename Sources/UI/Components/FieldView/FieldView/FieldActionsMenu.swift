import SwiftUI

struct FieldActionsMenu: View {
    @ObservedObject var viewModel: BaseFieldViewModel

    var body: some View {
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
}
