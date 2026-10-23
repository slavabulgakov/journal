import SwiftUI

struct FieldActionView: View {
    @ObservedObject var viewModel: FieldActionViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack {
            List {
                ClearButtonTextField(title: "Title", text: $viewModel.name)
                    .focused($focused)
                Section("URL template") {
                    TextEditorView(text: $viewModel.urlTemplate)
                }
            }
        }
        .navigationTitle(viewModel.navigationTitle)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done", systemImage: "checkmark", action: { viewModel.done() })
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isDoneDisabled)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", systemImage: "xmark", action: { viewModel.cancel() })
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
