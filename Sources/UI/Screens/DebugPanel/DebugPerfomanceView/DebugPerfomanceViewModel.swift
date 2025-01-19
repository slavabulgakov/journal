#if DEBUG
import Foundation
import CoreData

@MainActor
final class DebugPerfomanceViewModel: ObservableObject {
    enum Status: String {
        case idle
        case inProgress
    }
    let persistentContainer: NSPersistentContainer
    @Published var status = Status.idle
    @Published var max = "100000"
    @Published var titlePrefix = ""
    var disablesControls: Bool { status == .inProgress }
    @Published var folderTitle = ""
    @Published var newFolderTitle = ""
    private var maxCount: Int { Int(max)! }
    nonisolated private var randomString: String {
        let words = ["algorithm", "battery", "cache", "database", "encoder", "firewall", "gigabyte", "hardware", "input", "JavaScript",
                     "kernel", "latency", "middleware", "node", "object", "protocol", "query", "resolution", "syntax", "thread",
                     "uptime", "variable", "web", "XML", "YAML", "API", "backup", "cloud", "data", "encryption", "framework", "gateway",
                     "hyperlink", "interface", "JSON", "keystore", "loop", "metadata", "network", "operating", "port", "queue",
                     "root", "server", "token", "upload", "vector", "widget", "x-axis", "zip", "array", "buffer", "compiler", "debug",
                     "encryption", "flag", "graphic", "hash", "integrity", "join", "key", "library", "module", "null", "overflow",
                     "pointer", "query", "record", "stack", "tuple", "user", "version", "write", "access", "bandwidth", "client",
                     "default", "editor", "firmware", "graphics", "hex", "internet", "job", "keyboard", "load", "memory", "node",
                     "OS", "pixel", "QR", "RAM", "script", "text", "user", "value", "WiFi", "XML", "yield", "zip"]
        var content = [String]()
        for _ in 0..<Int.random(in: 1...3) {
            content.append(words.randomElement()!)
        }
        return content.joined(separator: " ")
    }

    init(_ coreData: CoreData) {
        persistentContainer = coreData.persistentContainer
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

    func generateActionLinks() {
        let titlePrefix = titlePrefix
        let notesCount = maxCount
        status = .inProgress
        perform {
            self.generateActionLinks($0, count: notesCount, titlePrefix: titlePrefix)
        }
    }

    nonisolated private func generateActionLinks(_ context: NSManagedObjectContext, count: Int, titlePrefix: String) {
        for index in 0 ..< count {
            let note = ActionLink.insert(into: context)
            note.title = "\(titlePrefix)title\(index)"
        }
    }

    nonisolated private func generateNotes(_ context: NSManagedObjectContext, count: Int, titlePrefix: String, in folder: Folder?, isDeleted: Bool) {
        for index in 0 ..< count {
            let title = "\(titlePrefix)title\(index)"
            let randomString = self.randomString
            let field = Field(id: UUID(), title: title, kind: .text(randomString))
            let data = try! JSONEncoder().encode([field])
            let note = Note.insert(context: context, folder: folder)
            if isDeleted {
                note.markAsDeletedByUser()
            }
            let fields = [field]
            let words = Set(title.words + fields.flatMap({ $0.title.words + $0.kind.words }))
            let tokens = words.map({ Token.findOrCreate(word: $0, context: context) })
            note.change(title: title, data: data, content: randomString, tokens: tokens)
        }
    }

    nonisolated private func generateFolderWithNotes(_ context: NSManagedObjectContext, notesCount: Int, index: Int, titlePrefix: String, isNoteDeleted: Bool) {
        let folder = Folder.insert(into: context)
        folder.change(title: "\(titlePrefix)\(index) \(self.randomString)", template: nil)
        generateNotes(context, count: notesCount, titlePrefix: titlePrefix, in: folder, isDeleted: isNoteDeleted)
    }

    private func perform(_ handle: @escaping @Sendable (NSManagedObjectContext) -> Void) {
        status = .inProgress
        Task.detached {
            let context = self.persistentContainer.newBackgroundContext()
            await context.perform {
                handle(context)
                self.save(context)
            }
            await self.setStatusIdle()
        }
    }

    nonisolated private func save(_ context: NSManagedObjectContext) {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                log(error, type: .error)
            }
        }
    }

    private func setStatusIdle() {
        status = .idle
    }

    func changeFolderTitle() {
        let title = folderTitle
        let targetTitle = newFolderTitle
        Task.detached {
            do {
                try await Task.sleep(nanoseconds: NSEC_PER_SEC * 5)
                let context = self.persistentContainer.newBackgroundContext()
                try await context.perform {
                    let request = Folder.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Folder.title), title)
                    let folder = try context.fetch(request).first!
                    folder.change(title: targetTitle, template: nil)
                    self.save(context)
                }
            } catch {}
        }
    }
}
#endif
