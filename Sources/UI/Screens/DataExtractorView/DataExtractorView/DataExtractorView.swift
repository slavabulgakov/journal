import SwiftUI

struct DataExtractorView: View {
    @ObservedObject var viewModel: DataExtractorViewModel

    var body: some View {
        VStack(alignment: .leading) {
            if !viewModel.isVariablesListScrollHidden {
                if #available(iOS 16.0, *) {
                    VariablesList(viewModel: viewModel)
                        .scrollDisabled(viewModel.variablesListScrollDisabled)
                } else {
                    VariablesList(viewModel: viewModel)
                }
            }
            Button(action: viewModel.toggleVariableButtonVisibility, label: {
                HStack {
                    Text(viewModel.variablesButtonText)
                    Image(systemName: viewModel.variablesButtonIcon)
                }
            })
            .buttonStyle(.bordered)
            .disabled(viewModel.isVariablesButtonDisabled)
            .padding([.leading, .trailing], 8)
            Button(action: { viewModel.isTextViewShown.toggle() }, label: {
                Image(systemName: viewModel.isTextViewShown ? "safari" : "text.alignleft")
            })
            if viewModel.isTextViewShown {
                TextView(text: $viewModel.text, selectedURL: $viewModel.currentURL)
            } else {
                WebView(url: $viewModel.currentURL)
            }
        }
        .animation(.default, value: viewModel.isVariablesListScrollHidden)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done", action: viewModel.done)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: viewModel.cancel)
            }
        }).errorAlert(error: $viewModel.error)
    }
}
