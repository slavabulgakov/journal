import CoreData
import RevenueCatUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct NotesListScreen<Config: SearchNotesConfig>: View {
    @State private var error: JournalError?
    @State private var isSearchPresented: Bool = false
    @State private var filesPickerIsShown = false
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
    @State private var displayPaywall = false

    private var supportedUTTypes: [UTType] {
        let requests: [any ExternalContentRequest] = [TextRequest(), FilesRequest()]
        return requests.flatMap(\.types)
    }

    var body: some View {
        NotesListView(
            content: content,
            swipeAction: .action(title: "Move", tintColor: .indigo, systemImage: "folder") { note in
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
            ToolbarItem(placement: .topBarTrailing) {
                HelpButton(displayHelp: $displayHelp)
            }
            if let folder = content.folder {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu("More", systemImage: "ellipsis") {
                        makeEditButton(folder)
                        makeImportMenu()
                        if !premiumSubscriptionManager.hasPremiumSubscription {
                            PremiumSubscriptionMenuButton(displayPaywall: $displayPaywall)
                        }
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
                        makeAddButton()
                    }
                } else {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu("More", systemImage: "ellipsis") {
                            makeImportMenu()
                            PremiumSubscriptionMenuButton(displayPaywall: $displayPaywall)
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        makeAddButton()
                    }
                }
            }
        })
        .sheet(isPresented: $displayPaywall) {
            PaywallView()
        }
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
            isPresented: $filesPickerIsShown,
            allowedContentTypes: [.item],
            allowsMultipleSelection: true,
            onCompletion: { result in
                switch result {
                case .success(let urls):
                    coordinator.showImportContentView(PrefilledExternalContent([.fileURL: urls.map(ExternalContentItem.fileURL)]), in: content.folder)
                case .failure(let failure):
                    error = .unexpected(originalError: failure)
                }
            }
        )
        .alert(error: $error) {}
        .notesSearchable(config: config, contextProvider: contextProvider, isPresented: $isSearchPresented, onNoteTap: coordinator.show)
        .onReceive(NotificationCenter.default.publisher(for: .searchActivated), perform: { _ in
            analytics.track(ImportTracking.Event.startByImportFromSearch)
            isSearchPresented = true
        })
        .onAppear {
            analytics.track(NoteTracking.Screen.notesList)
            checkPasteboardContent()
        }
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
        .environment(\.helpTag, .notes)
        .onReceive(
            NotificationCenter.default.publisher(for: .importPhotoFromCameraActivated)
        ) { _ in
            analytics.track(ImportTracking.Event.startByImportFromCamera)
            cameraIsShown = true
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .importFromPasteboardActivated)
        ) { _ in
            analytics.track(ImportTracking.Event.startByImportFromPasteboard)
            importFromPasteboard()
        }
        .onReceive(
            NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)
        ) { _ in
            checkPasteboardContent()
        }
        .onReceive(
            NotificationCenter.default.publisher(for: UIScene.willEnterForegroundNotification)
        ) { _ in
            checkPasteboardContent()
        }
        .environment(
            \.emptyListOverlayContent,
             EmptyListOverlayContent(
                title: "No notes",
                description: "Create a new note by tapping the + button above.",
                systemImage: "list.bullet"
             )
        )
    }

    private func checkPasteboardContent() {
        hasPasteboardContent = UIPasteboard.general.contains(pasteboardTypes: supportedUTTypes.map(\.identifier))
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
                Button("Files", action: {
                    analytics.track(ImportTracking.Event.fromFiles)
                    filesPickerIsShown = true
                })
                Button("Photos", action: {
                    analytics.track(ImportTracking.Event.fromPhotos)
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
                        analytics.track(ImportTracking.Event.fromCamera)
                        cameraIsShown = true
                    }
                }
                Button("From text", action: {
                    analytics.track(ImportTracking.Event.fromText)
                    coordinator.showImportContentView(EmptyExternalContent(), in: content.folder)
                })
                if hasPasteboardContent {
                    Button("From pasteboard", action: {
                        analytics.track(ImportTracking.Event.fromPasteboard)
                        importFromPasteboard()
                    })
                }
            }
        } label: {
            Label("Import", systemImage: "square.and.arrow.down")
        }
    }

    private func importFromPasteboard() {
        var externalContentItems = [UTType: ExternalContentItem]()
        let pasteboard = UIPasteboard.general
        for type in supportedUTTypes {
            switch type {
            case .text:
                if let string = pasteboard.string {
                    externalContentItems[type] = .text(string)
                }
            case .image:
                if let image = pasteboard.image {
                    let fileName = pasteboard.itemProviders.first?.suggestedName
                    externalContentItems[type] = .image(image: image, fileName: fileName)
                }
            default: break
            }
        }
        if !externalContentItems.isEmpty {
            coordinator.showImportContentView(PrefilledExternalContent(externalContentItems), in: content.folder)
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
