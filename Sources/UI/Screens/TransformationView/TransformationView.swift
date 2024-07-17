import SwiftUI

struct TransformationView: View {
    @ObservedObject var viewModel: TransformationViewModel

    var body: some View {
        List {
            Section("Regular expression") {
                TextEditor(text: $viewModel.regex).frame(height: 100)
            }
            Section("Pattern") {
                TextEditor(text: $viewModel.pattern).frame(height: 100)
            }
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
            Button("OK", role: .destructive, action: viewModel.replace)
            Button("Cancel", role: .cancel, action: {})
        }
    }
}
