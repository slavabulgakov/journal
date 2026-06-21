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

@MainActor
protocol RecentActionsScreenCoordinator {
    func openNote(for action: ActionEntry) throws(JournalError)
}

final class RecentActionsViewModel: BaseViewModel {
    private let coordinator: RecentActionsScreenCoordinator
    private let contextProvider: ContextProvider
    var viewContext: NSManagedObjectContext { contextProvider.viewContext }

    init(coordinator: RecentActionsScreenCoordinator, contextProvider: ContextProvider) {
        self.coordinator = coordinator
        self.contextProvider = contextProvider
        super.init()
    }

    func execute(_ action: ActionEntry) {
        run { () throws(JournalError) in
            switch action.actionType {
            case .url:
                let url = try URL(string: action.payload).unwrap()
                UIApplication.shared.open(url)
            case .copy:
                UIPasteboard.general.string = action.payload
            }
        }
    }

    func openNote(for action: ActionEntry) {
        run { () throws(JournalError) in
            try coordinator.openNote(for: action)
        }
    }

    func delete(_ action: ActionEntry) {
        run { () throws(JournalError) in
            viewContext.delete(action)
            try viewContext.journal.save()
        }
    }
}

struct RecentActionsList: View {
    @ObservedObject var viewModel: RecentActionsViewModel
    @FetchRequest var actions: FetchedResults<ActionEntry>

    var body: some View {
        List {
            Section {
                ForEach(actions, id: \.objectID) { action in
                    RecentActionRow(action: action, onTap: { viewModel.execute(action) }, onInfoTap: { viewModel.openNote(for: action) })
                        .swipeActions {
                            Button("Delete", role: .destructive) {
                                viewModel.delete(action)
                            }
                        }
                }
            } header: {
                Color.clear.frame(height: 15).listRowInsets(.init())
            }
        }
        .environment(\.defaultMinListHeaderHeight, 0)
        .navigationTitle("Recent actions")
        .errorAlert(error: $viewModel.error)
    }
}

struct RecentActionsScreen: View {
    @ObservedObject var viewModel: RecentActionsViewModel

    var body: some View {
        RecentActionsList(
            viewModel: viewModel,
            actions: FetchRequest(fetchRequest: ActionEntry.makeRecentFetchRequest())
        )
        .environment(\.managedObjectContext, viewModel.viewContext)
    }
}

private struct RecentActionRow: View {
    let action: ActionEntry
    let onTap: () -> Void
    let onInfoTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onTap) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(action.title)
                        .foregroundStyle(Color(.label))
                        .font(.headline)
                    Text(action.noteTitle)
                        .foregroundStyle(Color(.secondaryLabel))
                        .font(.subheadline)
                    Text(action.created.formatted(.dateTime))
                        .foregroundStyle(Color(.secondaryLabel))
                        .font(.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            Button(action: onInfoTap) {
                Image(systemName: "info.circle")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
    }
}
