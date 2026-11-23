#if DEBUG
import Foundation
import CoreData

@MainActor
final class DebugPerformanceViewModel: ObservableObject {
    enum Status: String {
        case idle
        case inProgress
    }
    let contextProvider: ContextProvider
    @Published var status = Status.idle
    @Published var max = "100000"
    @Published var titlePrefix = ""
    var disablesControls: Bool { status == .inProgress }
    @Published var folderTitle = ""
    @Published var newFolderTitle = ""
    private var maxCount: Int { Int(max)! }
    nonisolated private var randomString: String {
        var content = [String]()
        for _ in 0..<Int.random(in: 1...3) {
            content.append(words.randomElement()!)
        }
        return content.joined(separator: " ")
    }

    init(_ contextProvider: ContextProvider) {
        self.contextProvider = contextProvider
    }

    func generateFolders() {
        generateFolders(isNoteDeleted: false)
    }

    func generateFoldersWithDeletedNotes() {
        generateFolders(isNoteDeleted: true)
    }

    private func generateFolders(isNoteDeleted: Bool) {
        let titlePrefix = titlePrefix
        let maxCount = maxCount
        perform {
            for index in 0 ..< maxCount {
                self.generateFolderWithNotes($0, notesCount: 1, index: index, titlePrefix: titlePrefix, isNoteDeleted: isNoteDeleted)
            }
        }
    }

    func generateNotes() {
        let count = maxCount
        let titlePrefix = titlePrefix
        perform {
            self.generateNotes($0, count: count, titlePrefix: titlePrefix, in: nil, isDeleted: false)
        }
    }

    func generateFolderWithNotes() {
        let titlePrefix = titlePrefix
        let notesCount = maxCount
        status = .inProgress
        perform {
            self.generateFolderWithNotes($0, notesCount: notesCount, index: 0, titlePrefix: titlePrefix, isNoteDeleted: false)
        }
    }

    func generateCustomFieldDefinitions() {
        let namePrefix = titlePrefix
        let notesCount = maxCount
        status = .inProgress
        perform {
            self.generateCustomFieldDefinitions($0, count: notesCount, namePrefix: namePrefix)
        }
    }

    nonisolated private func generateCustomFieldDefinitions(_ context: NSManagedObjectContext, count: Int, namePrefix: String) {
        for index in 0 ..< count {
            let name = "\(namePrefix)name\(index)"
            _ = CustomFieldDefinition.insert(into: context, name: name, identifier: name)
        }
    }

    nonisolated private func generateNotes(_ context: NSManagedObjectContext, count: Int, titlePrefix: String, in folder: Folder?, isDeleted: Bool) {
        for index in 0 ..< count {
            let randomString = self.randomString
            let title = "\(titlePrefix)title\(index) \(randomString)"
            let field = Field(id: UUID(), title: title, kind: .text(randomString))
            let fields = try! Note.Fields(from: [field])
            let note = Note.insert(into: context, folder: folder)
            if isDeleted {
                note.markAsMovedToTrash()
            }
            note.change(fields)
        }
    }

    nonisolated private func generateFolderWithNotes(_ context: NSManagedObjectContext, notesCount: Int, index: Int, titlePrefix: String, isNoteDeleted: Bool) {
        let folder = Folder.insert(into: context)
        folder.change(title: "\(titlePrefix)\(index) \(self.randomString)", template: nil)
        generateNotes(context, count: notesCount, titlePrefix: titlePrefix, in: folder, isDeleted: isNoteDeleted)
    }

    private func perform(_ handle: @escaping @Sendable (NSManagedObjectContext) -> Void) {
        status = .inProgress
        let contextProvider = contextProvider
        Task.detached {
            let backgroundContext = contextProvider.makeNewBackgroundContext()
            await backgroundContext.perform {
                handle(backgroundContext)
                self.save(backgroundContext)
            }
            await self.setStatusIdle()
        }
    }

    nonisolated private func save(_ context: NSManagedObjectContext) {
        try! context.journal.save()
    }

    private func setStatusIdle() {
        status = .idle
    }

    func changeFolderTitle() {
        let title = folderTitle
        let targetTitle = newFolderTitle
        let contextProvider = contextProvider
        Task.detached {
            do {
                try await Task.sleep(nanoseconds: NSEC_PER_SEC * 5)
                let backgroundContext = contextProvider.makeNewBackgroundContext()
                try await backgroundContext.perform {
                    let request = Folder.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Folder.title), title)
                    let folder = try backgroundContext.fetch(request).first!
                    folder.change(title: targetTitle, template: nil)
                    self.save(backgroundContext)
                }
            } catch {}
        }
    }
}
#endif
