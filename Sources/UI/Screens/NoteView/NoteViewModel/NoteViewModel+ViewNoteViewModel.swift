import SwiftUI
import CoreData

extension NoteViewModel {
    final class ViewNoteViewModel: BaseViewModel {
        @Published var fields = [FieldViewModel]()
        @Published var scrollFieldID: UUID?
        var input: Data {
            didSet {
                loadFields()
            }
        }
        var datesText: LocalizedStringKey {
            "Last edited: \(edited, format: .full)\nCreated: \(created, format: .full)"
        }
        var output: Data {
            get throws(JournalError) {
                let fields = try fields.map(makeField)
                return try JSONEncoder().journal.encode(fields)
            }
        }
        private var created: Date
        @Published private var edited: Date
        private let note: Note
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinatorProtocol

        init(data: Data, created: Date, edited: Date, note: Note, viewContext: NSManagedObjectContext, coordinator: NoteViewCoordinatorProtocol) {
            self.input = data
            self.created = created
            self.edited = edited
            self.note = note
            self.viewContext = viewContext
            self.coordinator = coordinator
        }

        func loadFields() {
            run { () throws(JournalError) in
                fields = try JSONDecoder().journal.decode([Field].self, from: input).map({ FieldViewModel($0, note: note, viewContext: viewContext, showFile: coordinator.showFile) })
            }
        }

        func addTextField(_ text: String) {
            let field = Field(id: UUID(), title: "Text", kind: .text(text))
            fields.append(FieldViewModel(field, note: note, viewContext: viewContext, showFile: coordinator.showFile))
            scrollFieldID = field.id
            edited = .now
        }

        private func makeField(_ field: FieldViewModel) throws(JournalError) -> Field {
            let kind: Field.Kind
            switch field.kind {
            case .text(let value): kind = .text(value)
            case .phoneNumber(let value, _): kind = .phoneNumber(value)
            case .customFieldDefinition(let name, _, let variableValues):
                kind = .customFieldDefinition(name: name, variableValues: variableValues)
            case .attachment(let metadata, _):
                kind = .attachment(metadata.map({ .init(id: $0.id, fileName: $0.fileName) }))
            case .unsupported: throw JournalError.expected(localizedDescription: "Cannot save the field with unsupported type.")
            }

            return Field(id: field.id, title: field.title, kind: kind)
        }
    }
}
