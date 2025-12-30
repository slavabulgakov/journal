import SwiftUI

struct TransformView: View {
    @ObservedObject var viewModel: TransformViewModel

    var body: some View {
        List {
            Section("Regular expression") {
                TextEditor(text: $viewModel.regex).frame(minHeight: 100)
            }
            Section("Pattern") {
                TextEditor(text: $viewModel.pattern).frame(minHeight: 100)
            }
            Section(content: {
                TextEditor(text: $viewModel.example).frame(minHeight: 100)
            }, header: { Text("Exmaple") }, footer: { Text(viewModel.transformedExample) })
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
