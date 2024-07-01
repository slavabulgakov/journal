import SwiftUI

extension DataExtractorView {
    struct VariablesList: View {
        @ObservedObject var viewModel: DataExtractorViewModel

        var body: some View {
            List(viewModel.variableViewModels) { viewModel in
                VariableView(viewModel: viewModel)
            }
            .frame(height: viewModel.variablesListHeight)
            .listStyle(.plain)
        }
    }
}
