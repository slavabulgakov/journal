import SwiftUI

extension DataExtractorView {
    struct VariableView: View {
        @ObservedObject var viewModel: DataExtractorViewModel.VariableViewModel

        var body: some View {
            Picker("\(viewModel.variable) (\(viewModel.values.count))", selection: $viewModel.selectedValue) {
                ForEach(viewModel.allValues) { value in
                    Text(value.title).tag(value)
                }
            }.pickerStyle(.menu)
        }
    }
}
