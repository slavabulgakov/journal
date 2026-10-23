import SwiftUI

struct RegexView: View {
    @ObservedObject var viewModel: RegexViewModel

    var body: some View {
        List {
            Section("Regular expression") {
                TextEditorView(text: $viewModel.regex)
            }
            Section(content: {
                TextEditorView(text: $viewModel.example)
            }, header: { Text("Example") }, footer: { Text(viewModel.exampleMatches) })
        }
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
            Button("OK", role: .cancel, action: {})
        }
    }
}
