import SwiftUI

struct FieldActionView: View {
    @ObservedObject var viewModel: FieldActionViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack {
            List {
                ClearButtonTextField(title: "Action title", text: $viewModel.name)
                    .focused($focused)
                Section(
                    header: Text("URL template"),
                    footer: Text("When the user runs the action, a URL is generated using this template and opened in an app that supports it or in the default browser. You can insert placeholders such as `<attribute_name>` to represent the field’s attributes. When the action is executed, these placeholders are replaced with the corresponding attribute values.")
                ) {
                    TextEditorView(text: $viewModel.urlTemplate)
                }
            }
        }
        .navigationTitle("Field action")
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
