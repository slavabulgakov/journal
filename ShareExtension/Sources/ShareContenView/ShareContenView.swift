import SwiftUI

struct ShareContenView: View {
    @ObservedObject var viewModel: ShareContenViewModel

    var body: some View {
        List {
            Section(footer: Text("The app will open with this note after saving, if the toggle is on.")) {
                Toggle("Open the note in app", isOn: $viewModel.openInApp)
            }
            Section(header: Text("Save to:"), footer: Text(viewModel.notePickerButtonFooterText)) {
                Button(action: viewModel.showNotePicker) {
                    Text(viewModel.pickedNote?.title ?? "New note")
                }
            }
            Section(header: Text("This attachment will be saved")) {
                TextView(text: $viewModel.text, selectedURL: $viewModel.selectedURL, isEditable: true)
                    .frame(minHeight: 100)
            }
            Section(header: Text("Fields:")) {
                ForEach(viewModel.fields, id: \.id) { field in
                    FieldView(field: field)
                }
            }
        }
        .toolbar(content: {
            ToolbarItem(placement: .confirmationAction) {
                Button(viewModel.saveButtonTitle, action: viewModel.save)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: viewModel.cancel)
            }
        })
        .onAppear(perform: viewModel.loadSharedContent)
        .errorAlert(error: $viewModel.error)
    }
}
