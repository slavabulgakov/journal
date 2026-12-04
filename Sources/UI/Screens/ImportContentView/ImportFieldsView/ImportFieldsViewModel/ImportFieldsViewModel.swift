import Combine
import CoreData
import SwiftUI

@MainActor
final class ImportFieldsViewModel: BaseViewModel {
    @Published var pickedNote: PickedNote?
    @Published var openInApp = false

    let viewContext: NSManagedObjectContext
    var saveButtonTitle: LocalizedStringResource { openInApp ? "Open in \(Constants.appName)" : "Save" }
    var notePickerButtonFooterText: LocalizedStringResource {
        let text: LocalizedStringResource = "The selected fields will be saved"
        switch pickedNote {
        case .note(let note):
            let note = note.object(from: viewContext)
            return "\(text) to the note \"\(note.title)\"."
        case .newNoteIn(let folder):
            let folder = folder.object(from: viewContext)
            return "\(text) in a new note in the folder \"\(folder.title)\"."
        case nil:
            return "\(text) in a new note."
        }
    }
    var notePickerButtonText: String {
        switch pickedNote {
        case .note(let note):
            let note = note.object(from: viewContext)
            return note.title
        case .newNoteIn(let folder):
            let folder = folder.object(from: viewContext)
            return "\(folder.title) — New note"
        case nil:
            return "New note"
        }
    }
    private weak var coordinator: ImportFieldsViewCoordinatorProtocol?
    private var cancellable: AnyCancellable?
    private let analytics: AnalyticsManagerProtocol
    private let premiumSubscriptionManager: PremiumSubscriptionManagerProtocol

    init(
        coordinator: ImportFieldsViewCoordinatorProtocol,
        folder: EntityID<Folder>? = nil,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider,
        analytics: AnalyticsManagerProtocol,
        premiumSubscriptionManager: PremiumSubscriptionManagerProtocol
    ) {
        self.coordinator = coordinator
        viewContext = contextProvider.viewContext
        self.analytics = analytics
        self.premiumSubscriptionManager = premiumSubscriptionManager
        super.init()
        if let folder {
            pickedNote = .newNoteIn(folder)
        }
        cancellable = entityListenersManager.add(listener: self)
    }

    func trackSeenEvent() {
        analytics.track(ImportTracking.Screen.importFields)
    }

    func showNotePicker() {
        coordinator?.showNotePicker(onFinish: { [weak self] in
            self?.pickedNote = $0
        })
    }

    func cancel() {
        analytics.track(ImportTracking.Event.cancelled)
        coordinator?.cancelSharing()
    }

    func checkPremiumAndSave(selectedFields: [Field]) {
        let activeNotesCount: Int
        do {
            activeNotesCount = try viewContext.journal.count(for: Note.makeDefaultFetchRequest())
        } catch {
            self.error = error
            log(error)
            return
        }
        guard !premiumSubscriptionManager.hasPremiumSubscription && shouldAddNewNote && activeNotesCount >= Constants.maxFreeNotesCount else {
            save(selectedFields: selectedFields)
            return
        }

        coordinator?.showPremiumLimitWarning(
            maxFreeNotesCount: Constants.maxFreeNotesCount,
            activeNotesCount: activeNotesCount,
            onFinish: { [weak self] success in
                if success {
                    self?.save(selectedFields: selectedFields)
                }
            }
        )
    }

    private var shouldAddNewNote: Bool {
        if case .note = pickedNote {
            false
        } else {
            true
        }
    }

    private func save(selectedFields: [Field]) {
        run { () throws(JournalError) in
            let existingFields: [Field]
            switch pickedNote {
            case .note(let pickedNote):
                let note = pickedNote.object(from: viewContext)
                existingFields = try JSONDecoder().journal.decode([Field].self, from: note.data)
            case .newNoteIn, nil:
                existingFields = []
            }
            let allFields = try Note.Fields(from: existingFields + selectedFields)

            let note: Note
            switch pickedNote {
            case .note(let pickedNote):
                note = pickedNote.object(from: viewContext)
            case .newNoteIn(let folder):
                let folder = folder.object(from: viewContext)
                note = Note.insert(into: viewContext, folder: folder)
            case nil:
                note = Note.insert(into: viewContext, folder: nil)
            }

            note.change(allFields)
            try viewContext.journal.saveOrRollback()
            analytics.track(ImportTracking.Event.saved)
            coordinator?.completeSharing()
            if openInApp {
                try coordinator?.openNoteInApp(noteId: note.id.uuidString)
            }
        }
    }
}
