import SwiftUI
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
                Button(action: viewModel.showCallerIDSettings) {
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

struct CallerIDSettingsView: View {
    private struct Instruction: Identifiable {
        let id: String
        let systemImage: String
        let text: String
    }

    private let instructions = [
        Instruction(id: "settings", systemImage: "gearshape.fill", text: "Go to iPhone Settings"),
        Instruction(id: "phone", systemImage: "phone.fill", text: "Select \"Phone\""),
        Instruction(id: "blocking", systemImage: "list.bullet.rectangle.portrait.fill", text: "Then tap \"Call Blocking & Identification\""),
        Instruction(id: "toggle", systemImage: "switch.2", text: "Switch the toggle next to the app icon"),
    ]

    var body: some View {
        List {
            Section {
                Text("Turn on Caller ID in iPhone Settings to show caller identification from the app.")
                Text("The app has no access to information about incoming calls on your device.")
                Text("IT IS VERY EASY TO TURN CALLER ID ON, JUST FOLLOW THESE STEPS:")
                    .textCase(.uppercase)
                    .foregroundStyle(.secondary)
                ForEach(instructions) { instruction in
                    HStack(alignment: .top, spacing: 16) {
                        Image(systemName: instruction.systemImage)
                            .frame(width: 32)
                            .foregroundStyle(.secondary)
                        Text(instruction.text)
                    }
                    .padding(.vertical, 8)
                }
            }

            Section {
                Button("Go to iPhone settings", action: openCallBlockingSettings)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .navigationTitle("Caller ID")
    }

    private func openCallBlockingSettings() {
        open(urls: [
            "App-prefs:Phone&path=CALL_BLOCKING_ID",
            "App-Prefs:Phone&path=CALL_BLOCKING_ID",
            "App-prefs:root=Phone&path=CALL_BLOCKING_ID",
            "App-Prefs:root=Phone&path=CALL_BLOCKING_ID",
            UIApplication.openSettingsURLString,
        ])
    }

    private func open(urls: [String], index: Int = 0) {
        guard index < urls.count, let url = URL(string: urls[index]) else { return }
        UIApplication.shared.open(url, options: [:]) { success in
            guard !success else { return }
            open(urls: urls, index: index + 1)
        }
    }
}
