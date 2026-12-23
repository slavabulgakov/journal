import SwiftUI
import CoreData

extension NoteViewModel {
    final class ViewNoteViewModel: BaseViewModel {
        @Published var fields = [FieldItem]()
        @Published var scrollFieldID: UUID?
        var input: Data {
            didSet {
                loadFields()
            }
        }
        var datesText: LocalizedStringKey {
            "Last edited: \(edited, format: .full)\nCreated: \(created, format: .full)"
        }
        var output: [Field] {
            get throws(JournalError) {
                try fields.map(makeField)
            }
        }
        private var created: Date
        @Published private var edited: Date
        private let note: Note
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinatorProtocol
        private let mapSnapshotService: MapSnapshotService

        init(note: Note, viewContext: NSManagedObjectContext, mapSnapshotService: MapSnapshotService, coordinator: NoteViewCoordinatorProtocol) {
            input = note.data
            created = note.created
            edited = note.edited
            self.note = note
            self.viewContext = viewContext
            self.coordinator = coordinator
            self.mapSnapshotService = mapSnapshotService
        }

        func loadFields() {
            run { () throws(JournalError) in
                fields = try JSONDecoder().journal.decode([Field].self, from: input).map({ field throws(JournalError) in
                    switch field.kind {
                    case .location(let lat, let lon):
                        let doubleLat = try Double(lat).unwrap()
                        let doubleLon = try Double(lon).unwrap()
                        return .location(
                            LocationFieldViewModel(
                                id: field.id,
                                title: field.title,
                                lat: doubleLat,
                                lon: doubleLon,
                                note: note,
                                viewContext: viewContext,
                                mapSnapshotService: mapSnapshotService
                            )
                        )
                    case .text, .phoneNumber, .customFieldDefinition, .attachment, .unsupported:
                        return .regular(
                            FieldViewModel(
                                field,
                                note: note,
                                viewContext: viewContext,
                                showFile: coordinator.showFile
                            )
                        )
                    }
                })
            }
        }

        func addTextField(_ text: String) {
            let field = Field(
                id: UUID(),
                title: String(localized: "Text"),
                kind: .text(text)
            )
            fields.append(.regular(FieldViewModel(field, note: note, viewContext: viewContext, showFile: coordinator.showFile)))
            scrollFieldID = field.id
            edited = .now
        }

        private func makeField(_ field: FieldItem) throws(JournalError) -> Field {
            let kind: Field.Kind
            let title: String
            switch field {
            case .regular(let vm):
                title = vm.title
                switch vm.kind {
                case .text(let value): kind = .text(value)
                case .phoneNumber(let value, _): kind = .phoneNumber(value)
                case .customFieldDefinition(let identifier, let name, _, let variableValues):
                    kind = .customFieldDefinition(identifier: identifier, name: name, variableValues: variableValues)
                case .attachment(let metadata, _):
                    kind = .attachment(metadata.map({ .init(id: $0.id, fileName: $0.fileName) }))
                case .unsupported: throw .expected("Cannot save the field with unsupported type.")
                }
            case .location(let vm):
                title = vm.title
                kind = .location(lat: "\(vm.lat)", lon: "\(vm.lon)")
            }

            return Field(id: field.id, title: title, kind: kind)
        }
    }
}
