import SwiftUI

struct ImportFieldsView: View {
    @ObservedObject var viewModel: ImportFieldsViewModel
    var extractFieldsViewModel: ExtractFieldsViewModel

    var body: some View {
        ExtractFieldsView(viewModel: extractFieldsViewModel) {
            Section(footer: Text("The app will open with this note after saving, if the toggle is on.")) {
                Toggle("Open the note in app", isOn: $viewModel.openInApp)
            }
            Section {
                Button(action: viewModel.showNotePicker) {
                    Text(viewModel.notePickerButtonText)
                }
            } header: {
                Text("Save to:")
            } footer: {
                Text(viewModel.notePickerButtonFooterText)
            }
        }
        .errorAlert(error: $viewModel.error)
        .toolbar(content: {
            ToolbarItem(placement: .confirmationAction) {
                Button(viewModel.saveButtonTitle, action: {
                    extractFieldsViewModel.cancel()
                    viewModel.checkPremiumAndSave(selectedFields: extractFieldsViewModel.selectedFields)
                })
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", systemImage: "xmark", action: {
                    extractFieldsViewModel.cancel()
                    viewModel.cancel()
                })
            }
        })
        .onAppear(perform: viewModel.trackSeenEvent)
    }
}
