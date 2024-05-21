import SwiftUI
import CoreData
import Combine

@MainActor
final class FieldsViewModel: ObservableObject {
    @Published var editFields = [EditFieldViewModel]()
    @Published var fields = [FieldViewModel]()
    var data: Data {
        get throws {
            try JSONEncoder().encode(editFields.map(makeField))
        }
    }
    private let context: NSManagedObjectContext
    private let addActionLink: () -> AnyPublisher<ActionLinksListItem, Never>
    private let showFile: (URL) -> Void
    
    init(
        _ context: NSManagedObjectContext,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>,
        showFile: @escaping (URL) -> Void
    ) {
        self.context = context
        self.addActionLink = addActionLink
        self.showFile = showFile
    }
    
    func add() {
        editFields.append(EditFieldViewModel(context: context, addActionLink: addActionLink, delete: { [weak self] in
            self?.delete(item: $0)
        }))
    }

    private func delete(item: EditFieldViewModel) {
        editFields.removeAll(where: { $0.id == item.id })
    }
    
    func loadFields(data: Data) throws {
        fields = try JSONDecoder().decode([Field].self, from: data).map({ FieldViewModel($0, context: context, showFile: showFile) })
    }

    func loadEditFields(data: Data) throws {
        editFields = try JSONDecoder().decode([Field].self, from: data).map({
            try EditFieldViewModel(
                field: $0,
                context: context,
                addActionLink: addActionLink,
                delete: { [weak self] in
                    self?.delete(item: $0)
                }
            )
        })
    }

    private func makeField(_ field: EditFieldViewModel) throws -> Field {
        let kind: Field.Kind
        switch field.kind {
        case .text(let value): kind = .text(value.value)
        case .number(let value): kind = .number(value.value)
        case .note(let value): kind = .note(value.value)
        case .actionLink(let link): kind = .actionLink(linkId: link.link.id, values: link.values.map(\.value))
        case .attachment(let value): kind = .attachment(value.value.map({ Field.Kind.Attachment(id: $0.id, fileName: $0.fileName) }))
        case .unsupported: throw JournalError.unexpected(localizedDescription: "Cannot save the field with unsupported type.")
        }

        return Field(id: field.id, title: field.title, kind: kind)
    }
}
