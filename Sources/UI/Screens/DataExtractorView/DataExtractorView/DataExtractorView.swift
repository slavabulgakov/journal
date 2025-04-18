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
            switch viewModel.mode {
            case .fieldPicker:
                FieldPickerView(data: viewModel.data, onFieldPicked: {
                    viewModel.text = $0
                    viewModel.mode = .text
                })
            case .text:
                TextView(text: $viewModel.text, selectedURL: $viewModel.currentURL, isEditable: false)
            case .web:
                WebView(url: $viewModel.currentURL, onContentChange: { viewModel.webViewContent = $0 })
            }
        }
        .animation(.default, value: viewModel.isVariablesListScrollHidden)
        .animation(.default, value: viewModel.variablesListHeight)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.mode != .fieldPicker {
                    Button(action: {
                        if viewModel.mode == .text {
                            viewModel.mode = .web
                        } else {
                            viewModel.mode = .text
                        }
                    }, label: {
                        Image(systemName: viewModel.textViewButtonSystemIconName)
                    })
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done", action: viewModel.done)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if viewModel.mode == .fieldPicker {
                    Button("Cancel", action: viewModel.cancel)
                } else {
                    Button(action: { viewModel.mode = .fieldPicker }, label: {
                        HStack {
                            Image(systemName: "chevron.backward")
                            Text("Back")
                        }
                    })
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
