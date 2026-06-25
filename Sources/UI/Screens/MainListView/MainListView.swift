import SwiftUI
import CoreData
import UniformTypeIdentifiers
import UIKit

struct MainListView: View {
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
    @ObservedObject var viewModel: MainListViewModel
    private var coordinator: MainListViewCoordinator
    @State private var filesPickerState = FilesPickerState()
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
                Button("Fields", action: coordinator.showCustomFieldDefinitions)
                Button("Recent actions", action: coordinator.showRecentActions)
                Button(action: coordinator.showCallerIDSettings) {
                    HStack {
                        Text("Caller ID")
                        Spacer()
                        Text(viewModel.callerIDStatusTitle)
                            .foregroundStyle(.secondary)
                    }
                }
            }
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
        .navigationTitle("Menu")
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
