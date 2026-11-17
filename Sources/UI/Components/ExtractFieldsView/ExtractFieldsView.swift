import SwiftUI

struct ExtractFieldsView<Content: View>: View {
    @ObservedObject var viewModel: ExtractFieldsViewModel
    @State private var showGoogleConsentScreen = false
    @FocusState private var isTextEditorFocused: Bool
    var content: Content

    init(viewModel: ExtractFieldsViewModel, @ViewBuilder content: () -> Content) {
        self.viewModel = viewModel
        self.content = content()
    }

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
            content
            Section(header: Text("Fields are extracted from this text")) {
                TextEditorView(text: $viewModel.text)
                    .focused($isTextEditorFocused)
                    .toolbar {
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()
                            Button("Done") {
                                isTextEditorFocused = false
                            }
                        }
                    }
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
                    Text("Found fields")
                    if viewModel.isLinkResolving {
                        ProgressView()
                    } else if !isTextEditorFocused && viewModel.hasLinks {
                        Button(
                            "Extract from links",
                            systemImage: "arrow.trianglehead.clockwise.rotate.90",
                            action: viewModel.resolveLinks
                        )
                        .labelStyle(.iconOnly)
                    }
                    Spacer()
                    if viewModel.isSelectFieldsButtonShown {
                        Button(viewModel.selectButtonTitle, action: viewModel.onSelectButtonTapped)
                    }
                }
            })
        }
        .scrollDismissesKeyboard(.immediately)
        .animation(.default, value: viewModel.needsCookieConsent)
        .onAppear(perform: viewModel.loadSharedContent)
        .alert(error: $viewModel.error) {}
        .sheet(isPresented: $showGoogleConsentScreen, onDismiss: viewModel.resolveLinks, content: {
            GoogleConsentWebScreen(onDone: { showGoogleConsentScreen = false })
        })
        .onChange(of: isTextEditorFocused) { value in
            viewModel.isTextEditorFocused = value
        }
    }
}
