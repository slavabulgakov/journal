import Foundation
import CoreData

@MainActor
final class DebugPerfomanceViewModel: ObservableObject {
    enum Status: String {
        case idle
        case inProgress
    }
    let context: NSManagedObjectContext
    static let words = ["algorithm", "battery", "cache", "database", "encoder", "firewall", "gigabyte", "hardware", "input", "JavaScript",
                        "kernel", "latency", "middleware", "node", "object", "protocol", "query", "resolution", "syntax", "thread",
                        "uptime", "variable", "web", "XML", "YAML", "API", "backup", "cloud", "data", "encryption", "framework", "gateway",
                        "hyperlink", "interface", "JSON", "keystore", "loop", "metadata", "network", "operating", "port", "queue",
                        "root", "server", "token", "upload", "vector", "widget", "x-axis", "zip", "array", "buffer", "compiler", "debug",
                        "encryption", "flag", "graphic", "hash", "integrity", "join", "key", "library", "module", "null", "overflow",
                        "pointer", "query", "record", "stack", "tuple", "user", "version", "write", "access", "bandwidth", "client",
                        "default", "editor", "firmware", "graphics", "hex", "internet", "job", "keyboard", "load", "memory", "node",
                        "OS", "pixel", "QR", "RAM", "script", "text", "user", "value", "WiFi", "XML", "yield", "zip"]
    @Published var status = Status.idle
    @Published var max = "100000"
    @Published var titlePrefix = ""
    var disablesControls: Bool { status == .inProgress }
    private var randomString: String {
        var content = [String]()
        for _ in 0..<Int.random(in: 1...3) {
            content.append(Self.words.randomElement()!)
        }
        return content.joined(separator: " ")
    }

    init(_ context: NSManagedObjectContext) {
        self.context = context
    }

    func generateNotes(in folder: Folder?) {
        updateUIAndRun {
            let max = Int(self.max)!
            for index in 0 ..< max {
                let title = "\(self.titlePrefix)title\(index)"
                let field = Field(id: UUID(), title: title, kind: .text(title))
                let data = try! JSONEncoder().encode([field])
                let note = Note.insert(context: self.context, folder: folder)
                note.change(title: title, data: data, content: self.randomString)
            }
            if self.context.hasChanges {
                do {
                    try self.context.save()
                } catch {
                    log(error, type: .error)
                }
            }
        }
    }

    func generateFolderWithNotes() {
        updateUIAndRun {
            let folder = Folder.insert(into: self.context)
            folder.change(title: "\(self.titlePrefix)\(self.randomString)", template: nil)
            self.generateNotes(in: folder)
            if self.context.hasChanges {
                do {
                    try self.context.save()
                } catch {
                    log(error, type: .error)
                }
            }
        }
    }

    private func updateUIAndRun(_ task: @MainActor @escaping () -> Void) {
        status = .inProgress
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 300_000)
            task()
            status = .idle
        }
    }
}
