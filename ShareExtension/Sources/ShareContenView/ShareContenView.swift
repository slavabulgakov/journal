import SwiftUI

struct ShareContenView: View {
    @State private var text = ""
    @ObservedObject var viewModel: ShareContenViewModel

    var body: some View {
        List {
            Section(header: Text("Save to:")) {
                Button(action: viewModel.showNotePicker) {
                    Text(viewModel.pickedNote?.title ?? "New note")
                }
            }
            Section(header: Text("This attachment will be saved")) {
                TextEditor(text: $text).frame(minHeight: 50)
            }
        }
        .toolbar(content: {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: {})
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: viewModel.cancel)
            }
        })
    }
}
