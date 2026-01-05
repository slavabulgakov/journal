import SwiftUI

struct ImportFieldsView: View {
    @ObservedObject var viewModel: ImportFieldsViewModel
    @State private var showGoogleConsentScreen = false
    @FocusState private var isTextEditorFocused: Bool

    var body: some View {
        List {
            if viewModel.needsCookieConsent {
                Section(
                    header: Text("⚠️ Please accept Google cookies."),
                    footer: Text("Before providing the expanded link Google asks you to accept or decline cookies. Please tap to the button above to show the consent dialog. Then scroll to the bottom of the page and accept or decline cookies there.")
                ) {
                    Button("Show consent dialog", action: { showGoogleConsentScreen = true })
                }
            }
            Section(footer: Text("The app will open with this note after saving, if the toggle is on.")) {
                Toggle("Open the note in app", isOn: $viewModel.openInApp)
            }
            Section {
                Button(action: viewModel.showNotePicker) {
                    Text(viewModel.notePickerButtonText)
                }
            } header: {
                Text("Save to:")
                    .onTapGesture(count: Constants.showDebugPanelTapNumberThreshold, perform: {
                        NotificationCenter.default.post(name: .debugPanelHasActivated, object: nil)
                    })
            } footer: {
                Text(viewModel.notePickerButtonFooterText)
            }
            Section(content: {
                if viewModel.fieldViewModels.isEmpty {
                    Text("No fields found.")
                } else {
                    ForEach(viewModel.fieldViewModels, id: \.id) { field in
                        ImportFieldView(field: field)
                    }
                }
            }, header: {
                HStack {
                    Text("Extracted fields")
                    if viewModel.isLinkResolving {
                        ProgressView()
                    }
                    Spacer()
                    if viewModel.isSelectFieldsButtonShown {
                        Button(viewModel.selectButtonTitle, action: viewModel.onSelectButtonTapped)
                    }
                }
            })
            Section(header: Text("Fields are extracted from this text:")) {
                TextEditor(text: $viewModel.text)
                    .frame(minHeight: 100)
                    .focused($isTextEditorFocused)
                    .toolbar {
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()
                            Button("Done") {
                                isTextEditorFocused = false
                            }
                        }
                    }
                    .textInputAutocapitalization(.never)
            }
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
        .onChange(of: isTextEditorFocused) { value in
            viewModel.isTextEditorFocused = value
        }
    }
}
