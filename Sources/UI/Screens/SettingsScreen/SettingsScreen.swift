import SwiftUI
import UniformTypeIdentifiers

struct SettingsScreen: View {
    struct FilesPickerState {
        var isPresented = false
        var isCustomFieldDefinition = false

        mutating func presentFilesPicker() {
            isCustomFieldDefinition = false
            isPresented = true
        }

        mutating func presentCustomFieldDefinitionPicker() {
            isCustomFieldDefinition = true
            isPresented = true
        }
    }
    @ObservedObject var viewModel: SettingsScreenViewModel
    private var coordinator: SettingsScreenCoordinator
    @State private var filesPickerState = FilesPickerState()
    @State private var photoPickerIsShown = false
    @State private var settingsAlertIsShown = false

    init(viewModel: SettingsScreenViewModel, coordinator: SettingsScreenCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    var body: some View {
        List {
            Section {
                HStack {
                    Button("Fields", action: coordinator.showCustomFieldDefinitions)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Color(.secondaryLabel))
                }
                Button(action: coordinator.showCallerIDSettings) {
                    HStack {
                        Text("Caller ID")
                        Spacer()
                        Text(viewModel.callerIDStatusTitle)
                            .foregroundStyle(.secondary)
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Color(.secondaryLabel))
                    }
                }
            }
            .foregroundStyle(Color(.label))
            Section {
                Menu {
                    Section {
                        Button("Files", action: { filesPickerState.presentFilesPicker() })
                        Button("Field", action: { filesPickerState.presentCustomFieldDefinitionPicker() })
                        Button("Photos", action: {
                            Task {
                                if await requestGalleryAuthorizationIfNeeded() {
                                    photoPickerIsShown.toggle()
                                } else {
                                    settingsAlertIsShown.toggle()
                                }
                            }
                        })
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            Button("From camera") { viewModel.importPhotoFromCamera() }
                        }
                        Button("From text", action: viewModel.importFromText)
                            .onAppear(perform: viewModel.checkPasteboardContent)
                        if viewModel.hasPasteboardContent {
                            Button("From pasteboard", action: viewModel.importFromPasteboard)
                        }
                    } header: {
                        Text("Import...")
                    }
                } label: {
                    HStack {
                        Label("Import...", systemImage: "square.and.arrow.down")
                        Spacer()
                        Image(systemName: "chevron.down")
                    }
                }
            }
            Section("About") {
                Button("Report bug") {
                    NotificationCenter.default.post(
                        name: .feedbackHasActivated,
                        object: nil,
                        userInfo: FeedbackScreenConfig(showShakeToFeedbackToggle: true).makeDictionary()
                    )
                }
                Text("App version: \(viewModel.appVersion)")
            }
        }
        .photosPicker(isPresented: $photoPickerIsShown, onCompletion: viewModel.addAttachments)
        .galleryAccessAlert(isPresented: $settingsAlertIsShown)
        .camera(isPresented: $viewModel.cameraIsShown, completion: { result in
            viewModel.addAttachments(result.map({ [$0] }))
        })
        .navigationTitle("Settings")
        .task {
            await viewModel.updateCallerIDStatus()
        }
        .errorAlert(error: $viewModel.error)
        .fileImporter(
            isPresented: $filesPickerState.isPresented,
            allowedContentTypes: filesPickerState.isCustomFieldDefinition ? [.fild] : [.item],
            allowsMultipleSelection: !filesPickerState.isCustomFieldDefinition,
            onCompletion: { result in
                viewModel.importFiles(result, isCustomFieldDefinition: filesPickerState.isCustomFieldDefinition)
            }
        )
    }
}
