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
                        let location = try Location(lat: lat, lon: lon)
                        return .location(
                            LocationFieldViewModel(
                                id: field.id,
                                title: field.title,
                                location: location,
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
                kind = try makeRegularFieldKind(vm)
            case .location(let vm):
                title = vm.title
                kind = .location(lat: vm.location.stringLat, lon: vm.location.stringLon)
            }
            return Field(id: field.id, title: title, kind: kind)
        }

        private func makeRegularFieldKind(_ vm: FieldViewModel) throws(JournalError) -> Field.Kind {
            switch vm.kind {
            case .text(let value): return .text(value)
            case .phoneNumber(let value, _): return .phoneNumber(value)
            case .customFieldDefinition(let identifier, let name, _, let variableValues):
                return .customFieldDefinition(identifier: identifier, name: name, variableValues: variableValues)
            case .attachment(let metadata, _):
                return .attachment(metadata.map({ .init(id: $0.id, fileName: $0.fileName) }))
            case .unsupported: throw .expected("Cannot save the field with unsupported type.")
            }
        }
    }
}
