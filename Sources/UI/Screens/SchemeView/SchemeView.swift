import SwiftUI

struct SchemeView: View {
    @ObservedObject var viewModel: SchemeViewModel

    var body: some View {
        VStack {
            List {
                TextInput("Title", text: $viewModel.name)
                TextInput("URL pattern", text: $viewModel.urlPattern)
            }
        }
        .navigationTitle("SchemeView")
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
