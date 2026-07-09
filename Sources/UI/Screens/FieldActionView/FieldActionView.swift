import SwiftUI

struct FieldActionView: View {
    @ObservedObject var viewModel: FieldActionViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack {
            List {
                TextInput("Title", text: $viewModel.name)
                    .focused($focused)
                Section("URL template") {
                    TextEditorView(text: $viewModel.urlTemplate)
                }
            }
        }
        .navigationTitle(viewModel.navigationTitle)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done", action: { viewModel.done() })
                    .disabled(viewModel.isDoneButtonDisabled)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: { viewModel.cancel() })
            }
        })
        .alert(viewModel.alertMessage, isPresented: $viewModel.isAlertShown) {
            Button("OK", action: {})
        }
        .onAppear(perform: {
            focused = true
        })
    }
}
