import Foundation
import CoreData

@MainActor
final class DebugPerfomanceViewModel: ObservableObject {
    let context: NSManagedObjectContext
    @Published var isButtonDisabled = false

    init(_ context: NSManagedObjectContext) {
        self.context = context
    }

    func generate() {
        isButtonDisabled = true
        Task { @MainActor in
            let max = 10000
            var notes = [Note]()
            for index in 0 ..< max {
                let title = "title\(index)"
                let field = Field(id: UUID(), title: title, kind: .text(title))
                let data = try! JSONEncoder().encode([field])
                let note = Note.insert(context: context, folder: nil)
                note.change(title: title, data: data, content: title)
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
