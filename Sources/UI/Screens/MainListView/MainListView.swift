import SwiftUI

struct MainListView: View {
    @ObservedObject var viewModel: MainListViewModel
    private var coordinator: MainListViewCoordinator
    @State private var filePickerIsShown = false
    @State private var photoPickerIsShown = false
    @State private var settingsAlertIsShown = false

    init(viewModel: MainListViewModel, coordinator: MainListViewCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    var body: some View {
        List {
            Section {
                Button("Folders", action: coordinator.showFoldersList)
                Button("Action Links", action: coordinator.showActionLinks)
                Button("Trash", action: coordinator.showTrash)
            }
            Section {
                Menu {
                    Section {
                        Button("Files", action: { filePickerIsShown.toggle() })
                        Button("Photos", action: {
                            Task {
                                if await requestGalleryAuthorizationIfNeeded() {
                                    photoPickerIsShown.toggle()
                                } else {
                                    settingsAlertIsShown.toggle()
                                }
                            }
                        })
                        Button("From text", action: viewModel.importFromText)
                            .onAppear(perform: viewModel.checkPasteboardContent)
                        if viewModel.hasPasteboardContent {
                            Button("From pasteboard", action: viewModel.importFromPasteboard)
                        }
                    } header: {
                        Text("Import...")
                    }
                } label: {
                    Text("Import...")
                }
            }
            Section(content: {}, footer: {
                Text("App version: \(viewModel.appVersion)")
                    .debugPanelGesture()
            })
        }
        .fileImporter(isPresented: $filePickerIsShown, allowedContentTypes: [.item], allowsMultipleSelection: true, onCompletion: viewModel.importFromFile(_:))
        .photosPicker(isPresented: $photoPickerIsShown, onCompletion: viewModel.addAttachments)
        .alert("The gallery access required.", isPresented: $settingsAlertIsShown, actions: {
            Button("Yes", action: openSettingsApp)
            Button("No", role: .cancel, action: {})
        }, message: {
            Text("You have not given permission to access the gallery. To be able to use this function, you must reactivate the permission in your settings. Please note that the app will restart after changing the authorization and your previous entries will be lost. Do you want to go to the settings?")
        })
        .navigationTitle("Menu")
        .errorAlert(error: $viewModel.error)
    }
}
