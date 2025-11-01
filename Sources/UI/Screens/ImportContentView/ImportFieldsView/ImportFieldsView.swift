import SwiftUI

struct ImportFieldsView: View {
    @ObservedObject var viewModel: ImportFieldsViewModel
    @State private var showGoogleConsentScreen = false

    var body: some View {
        List {
            if viewModel.needsCookieConsent {
                Section(
                    header: Text("⚠️ Please accept Google cookies."),
                    footer: Text("Before providing the expanded link Google asks you to accept or decline cookies. Please tap to the button above to show the consent dialog. Then scroll to the bottom of the page and accecpt or decline cookies there.")
                ) {
                    Button("Show consent dialog", action: { showGoogleConsentScreen = true })
                }
            }
            Section(footer: Text("The app will open with this note after saving, if the toggle is on.")) {
                Toggle("Open the note in app", isOn: $viewModel.openInApp)
            }
            Section(header: Text("Save to:"), footer: Text(viewModel.notePickerButtonFooterText)) {
                Button(action: viewModel.showNotePicker) {
                    Text(viewModel.notePickerButtonText)
                }
            }
            Section(header: Text("Selected fields will be saved:")) {
                ForEach(viewModel.fields, id: \.id) { field in
                    ImportFieldView(field: field)
                }
            }
            Section(
                content: {
                    TextView(text: $viewModel.text, selectedURL: .constant(nil), isEditing: false)
                        .frame(minHeight: 100)
                },
                header: {
                    if viewModel.isLinkResolving {
                        HStack {
                            Text("Extracting fields...")
                            ProgressView()
                        }
                    } else {
                        Text("Fields are extracted from the text")
                    }
                })
        }
        .animation(.default, value: viewModel.needsCookieConsent)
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
        .sheet(isPresented: $showGoogleConsentScreen, onDismiss: viewModel.resolveLinks, content: {
            GoogleConsentWebScreen(onDone: { showGoogleConsentScreen = false })
        })
    }
}
