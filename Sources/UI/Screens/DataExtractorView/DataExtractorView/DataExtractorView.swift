import SwiftUI

struct DataExtractorView: View {
    @ObservedObject var viewModel: DataExtractorViewModel

    var body: some View {
        VStack(alignment: .leading) {
            Button(action: viewModel.toggleVariableButtonVisibility, label: {
                HStack {
                    Text(viewModel.variablesButtonText)
                        .minimumScaleFactor(1)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                    Spacer()
                    Image(systemName: viewModel.variablesButtonIcon)
                }
            })
            .buttonStyle(.bordered)
            .disabled(viewModel.isVariablesButtonDisabled)
            .padding([.leading, .trailing], 8)
            if !viewModel.isVariablesListScrollHidden {
                if #available(iOS 16.0, *) {
                    VariablesList(viewModel: viewModel)
                        .scrollDisabled(viewModel.variablesListScrollDisabled)
                } else {
                    VariablesList(viewModel: viewModel)
                }
            }
            Divider()
            if viewModel.isTextViewShown {
                TextView(text: $viewModel.text, selectedURL: $viewModel.currentURL, isEditable: true)
            } else {
                WebView(url: $viewModel.currentURL, onContentChange: { viewModel.webViewContent = $0 })
            }
        }
        .animation(.default, value: viewModel.isVariablesListScrollHidden)
        .animation(.default, value: viewModel.variablesListHeight)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { viewModel.isTextViewShown.toggle() }, label: {
                    Image(systemName: viewModel.textViewButtonSystemIconName)
                })
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done", action: viewModel.done)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: viewModel.cancel)
            }
        })
        .onAppear(perform: viewModel.loadData)
        .errorAlert(error: $viewModel.error)
    }
}
