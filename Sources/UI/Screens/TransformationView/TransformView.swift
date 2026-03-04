import SwiftUI

struct TransformView: View {
    @ObservedObject var viewModel: TransformViewModel

    var body: some View {
        List {
            Section("Regular expression") {
                TextEditorView(text: $viewModel.regex)
            }
            Section("Pattern") {
                TextEditorView(text: $viewModel.pattern)
            }
            Section(content: {
                TextEditorView(text: $viewModel.example)
            }, header: { Text("Example") }, footer: { Text(viewModel.transformedExample) })
        }
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done", action: { viewModel.done() })
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: { viewModel.cancel() })
            }
        })
        .alert(viewModel.alertMessage, isPresented: $viewModel.isAlertShown) {
            Button("OK", action: {})
        }
    }
}
