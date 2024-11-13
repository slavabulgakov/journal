import Foundation
import CoreData

@MainActor
final class DebugPerfomanceViewModel: ObservableObject {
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
    @Published var isButtonDisabled = false
    var max = "100000"

    init(_ context: NSManagedObjectContext) {
        self.context = context
    }

    func generate() {
        isButtonDisabled = true
        Task { @MainActor in
            let max = Int(max)!
            var notes = [Note]()
            for index in 0 ..< max {
                let title = "title\(index)"
                var content = [String]()
                for _ in 0..<Int.random(in: 1...3) {
                    content.append(Self.words.randomElement()!)
                }
                let field = Field(id: UUID(), title: title, kind: .text(title))
                let data = try! JSONEncoder().encode([field])
                let note = Note.insert(context: context, folder: nil)
                note.change(title: title, data: data, content: content.joined(separator: " "))
                notes.append(note)
            }
            if context.hasChanges {
                do {
                    try context.save()
                } catch {
                    log(error, type: .error)
                }
            }
            isButtonDisabled = false
        }
    }
}
