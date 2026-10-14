import CoreData
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct NotesListScreen<Config: SearchNotesConfig>: View {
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

    @State private var error: Error?
    @State private var isSearchPresented: Bool = false
    @State private var filesPickerState = FilesPickerState()
    @State private var photoPickerIsShown = false
    @State private var settingsAlertIsShown = false
    @State private var cameraIsShown = false
    @State private var hasPasteboardContent = false
    var content: NotesListViewModel.Content
    var coordinator: NotesListScreenCoordinator
    var config: Config
    var entityListenersManager: EntityListenersManager
    var contextProvider: ContextProvider
    var syncMonitor: SyncMonitor
    var persistentContainer: NSPersistentContainer
    var analytics: AnalyticsManagerProtocol
    @ObservedObject var premiumSubscriptionManager: PremiumSubscriptionManager
    @State private var displayHelp = false

    private var supportedUTTypes: [UTType] {
        let requests: [any ExternalContentRequest] = [TextRequest(), FilesRequest(), FildRequest()]
        return requests.flatMap(\.types)
    }

    var body: some View {
        NotesListView(
            content: content,
            swipeAction: .action(title: "move", tintColor: .indigo, systemImage: "folder") { note in
                move(note)
            },
            onTap: coordinator.show,
            entityListenersManager: entityListenersManager,
            contextProvider: contextProvider,
            syncMonitor: syncMonitor,
            persistentContainer: persistentContainer,
            analytics: analytics
        )
        .toolbar(content: {
            if !premiumSubscriptionManager.hasPremiumSubscription {
                ToolbarItem(id: PremiumSubscriptionToolbarButton.toolbarItemID, placement: .topBarTrailing) {
                    PremiumSubscriptionToolbarButton()
                }
            }
            if let folder = content.folder {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu("More", systemImage: "ellipsis") {
                        makeEditButton(folder)
                        makeImportMenu()
                        HelpButton(displayHelp: $displayHelp)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    makeAddButton()
                }
            } else {
                if premiumSubscriptionManager.hasPremiumSubscription {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        makeImportMenu()
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        HelpButton(displayHelp: $displayHelp)
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        makeAddButton()
                    }
                } else {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu("More", systemImage: "ellipsis") {
                            makeImportMenu()
                            HelpButton(displayHelp: $displayHelp)
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        makeAddButton()
                    }
                }
            }
        })
        .photosPicker(isPresented: $photoPickerIsShown, onCompletion: { result in
            switch result {
            case .success(let attachments):
                coordinator.showImportContentView(AttachmentsExternalContent(attachments), in: content.folder)
            case .failure(let failure):
                error = failure
            }
        })
        .galleryAccessAlert(isPresented: $settingsAlertIsShown)
        .camera(isPresented: $cameraIsShown, completion: { result in
            switch result {
            case .success(let attachment):
                coordinator.showImportContentView(AttachmentsExternalContent([attachment]), in: content.folder)
            case .failure(let failure):
                error = failure
            }
        })
        .fileImporter(
            isPresented: $filesPickerState.isPresented,
            allowedContentTypes: filesPickerState.isCustomFieldDefinition ? [.fild] : [.item],
            allowsMultipleSelection: !filesPickerState.isCustomFieldDefinition,
            onCompletion: { result in
                switch result {
                case .success(let urls):
                    if filesPickerState.isCustomFieldDefinition {
                        let url = urls.first
                        if let url,
                           let uti = try? url.secure.resourceValues(forKeys: [.contentTypeKey]).contentType,
                           uti.conforms(to: .fild) {
                            coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(url)]), in: content.folder)
                        } else {
                            error = JournalError.unexpected()
                        }
                    } else {
                        coordinator.showImportContentView(PrefilledExternalContent([.fileURL: urls.map(ExternalContentItem.fileURL)]), in: content.folder)
                    }
                case .failure(let failure):
                    error = failure
                }
            }
        )
        .onAppear {
            hasPasteboardContent = UIPasteboard.general.contains(pasteboardTypes: supportedUTTypes.map(\.identifier))
        }
        .errorAlert(error: $error)
        .notesSearchable(config: config, contextProvider: contextProvider, isPresented: $isSearchPresented, onNoteTap: coordinator.show)
        .onReceive(NotificationCenter.default.publisher(for: .searchActivated), perform: { _ in
            isSearchPresented = true
        })
        .onAppear { analytics.track(NoteTracking.Screen.notesList) }
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
        .environment(\.helpTag, .notes)
    }

    private func makeAddButton() -> some View {
        Button("Add", systemImage: "plus", action: {
            let activeNotesCount: Int
            do throws(JournalError) {
                activeNotesCount = try contextProvider.viewContext.journal.count(for: Note.makeDefaultFetchRequest())
            } catch {
                self.error = error
                log(error)
                return
            }
            guard !premiumSubscriptionManager.hasPremiumSubscription && activeNotesCount >= Constants.maxFreeNotesCount else {
                coordinator.addNewNote(to: content.folder, onFinish: coordinator.show)
                return
            }
            coordinator.showPremiumLimitWarning(
                maxNotesCount: Constants.maxFreeNotesCount,
                activeNotesCount: activeNotesCount,
                onFinish: { success in
                    if success {
                        coordinator.addNewNote(to: content.folder, onFinish: coordinator.show)
                    }
                }
            )
        })
    }

    private func makeImportMenu() -> some View {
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
                    Button("From camera") {
                        cameraIsShown = true
                    }
                }
                Button("From text", action: {
                    coordinator.showImportContentView(EmptyExternalContent(), in: content.folder)
                })
                if hasPasteboardContent {
                    Button("From pasteboard", action: {
                        var externalContentItems = [UTType: ExternalContentItem]()
                        let pasteboard = UIPasteboard.general
                        loop: for type in supportedUTTypes {
                            switch type {
                            case .text:
                                if let string = pasteboard.string {
                                    externalContentItems[type] = .text(string)
                                }
                            case .image:
                                if let image = pasteboard.image {
                                    let fileName = pasteboard.itemProviders.first?.suggestedName
                                    externalContentItems[type] = .image(image: image, fileName: fileName)
                                    break loop
                                }
                            case .fild:
                                if let data = pasteboard.data(forPasteboardType: type.identifier), let fileName = pasteboard.itemProviders.first?.suggestedName {
                                    externalContentItems[type] = .fild(data, fileName: fileName)
                                    break loop
                                }
                            default: break
                            }
                        }
                        if !externalContentItems.isEmpty {
                            coordinator.showImportContentView(PrefilledExternalContent(externalContentItems), in: content.folder)
                        }
                    })
                }
            }
        } label: {
            Label("Import", systemImage: "square.and.arrow.down")
        }
    }

    private func makeEditButton(_ folder: EntityID<Folder>) -> some View {
        Button("Edit", systemImage: "pencil", action: {
            coordinator.showSettings(for: folder, onFinish: { _ in })
        })
    }

    private func move(_ note: Note) {
        coordinator.showFolderPicker { pickedFolder in
            let folder: Folder? = switch pickedFolder {
            case .folder(let folder):
                folder
            case .notesFolder:
                nil
            }
            note.changeFolder(to: folder)
            analytics.track(NoteTracking.Event.moved)
            save()
        }
    }

    private func save() {
        do throws(JournalError) {
            try contextProvider.viewContext.journal.saveOrRollback()
        } catch {
            self.error = error
        }
    }
}
