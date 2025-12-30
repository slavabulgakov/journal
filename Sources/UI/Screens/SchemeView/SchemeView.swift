import SwiftUI

struct SchemeView: View {
    @ObservedObject var viewModel: SchemeViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack {
            List {
                TextInput("Title", text: $viewModel.name)
                    .focused($focused)
                Section("URL pattern") {
                    TextEditor(text: $viewModel.urlPattern).frame(minHeight: 100)
                }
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
            Button("OK", action: {})
        }
        .onAppear(perform: {
            focused = true
        })
    }
}
