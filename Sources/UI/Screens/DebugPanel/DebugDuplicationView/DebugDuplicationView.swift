#if DEBUG
import SwiftUI
import CoreData

struct DebugDuplicationView: View {
    var viewContext: NSManagedObjectContext { contextProvider.viewContext }
    var contextProvider: ContextProvider

    var body: some View {
        ListView<DebugDuplicationListItemView>(
            makeFetchRequest: makeFetchRequest,
            headers: [],
            footers: [],
            swipeAction: .none,
            onTap: { _ in },
            onDelete: { _ in },
            viewContext: viewContext
        )
        .toolbar(content: {
            Button("Generate", action: generate)
        })
    }

    private func makeFetchRequest() -> NSFetchRequest<Folder> {
        Folder.makeDefaultFetchRequest()
    }

    private func generate() {
        var notes = [Note]()
        var folders = [Folder]()
        let foldersMaxNumber = 20
        let notesMaxNumber = 100
        for index in 0 ..< foldersMaxNumber {
            let title = makeTitle(index, max: foldersMaxNumber)
            let folder = Folder.insert(into: viewContext)
            folder.change(title: title, template: nil)
            folders.append(folder)
        }
        for index in 0 ..< notesMaxNumber {
            let title = makeTitle(index, max: notesMaxNumber)
            let note = Note.insert(into: viewContext, folder: nil)
            let data = try! JournalError.wrap(JSONEncoder().encode([Field(id: UUID(), title: "Text", kind: .text(title))]))
            try! note.change(data: data)
            notes.append(note)
        }
        for folder in folders {
            let shuffledNotes = notes.shuffled().prefix(5)
            for note in shuffledNotes {
                folder.insert(note)
            }
            notes.removeAll(where: { shuffledNotes.contains($0) })
        }
        try! viewContext.journal.save()
    }

    private func makeTitle(_ index: Int, max: Int) -> String {
        let count = "\(max)".count
        let zeros = (0 ..< (count - "\(index)".count)).map({ _ in "0" }).joined()
        return "\(zeros)\(index)"
    }
}
#endif
