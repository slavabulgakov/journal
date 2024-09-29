import SwiftUI
import CoreData

extension NoteViewModel {
    final class EditNoteViewModel: BaseViewModel {
        @Published var title: String
        @Published var fields = [EditFieldViewModel]()
        @Published var areKindsLoaded = false
        var input: Data? {
            didSet {
                loadFields()
            }
        }
        var output: Data {
            get throws {
                try JSONEncoder().encode(fields.map(makeField))
            }
        }

        var content: String {
            get throws {
                let fields = encode(try fields.map(makeField))
                return "\(title)\n\(fields)"
            }
        }
        
        var kinds: [EditFieldViewModel.Kind]
        
        private let context: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator
        private let externalContent: ExternalContent

        init(title: String, data: Data?, context: NSManagedObjectContext, coordinator: NoteViewCoordinator, externalContent: ExternalContent) {
            self.title = title
            self.input = data
            self.context = context
            self.coordinator = coordinator
            self.externalContent = externalContent
            kinds = [
                .text(.init(value: "")),
                .number(.init(value: "")),
                .note(.init(value: "")),
                .attachment(.init(context: context, attachment: nil))
            ]
        }

        func loadFields() {
            run {
                guard let input else {
                    fields = []
                    return
                }
                fields = try JSONDecoder().decode([Field].self, from: input).map({
                    try EditFieldViewModel(externalContent: externalContent, field: $0, context: context, delegate: self)
                })
            }
        }

        func addField(with kind: EditFieldViewModel.Kind) {
            fields.append(
                EditFieldViewModel(externalContent: externalContent, kind: kind, context: context, delegate: self)
            )
        }
        
        func addNewActionLinkField() {
            coordinator.addActionLink { link in
                let kind = EditFieldViewModel.Kind.actionLink(.init(link: link, values: []))
                self.kinds.append(kind)
                self.addField(with: kind)
            }
        }
        
        func loadActionLinkKinds() {
            guard !areKindsLoaded else { return }
            run {
                let fetchRequest = ActionLink.makeDefaultFetchRequest()
                kinds += try context.fetch(fetchRequest).map({ .actionLink(.init(link: $0, values: [])) })
                areKindsLoaded = true
            }
        }

        private func makeField(_ field: EditFieldViewModel) throws -> Field {
            let kind: Field.Kind
            switch field.kind {
            case .text(let value): kind = .text(value.value)
            case .number(let value): kind = .number(value.value)
            case .note(let value): kind = .note(value.value)
            case .actionLink(let link): 
                let variableValues = Dictionary(link.values.map({ ($0.variable, $0.value) }), uniquingKeysWith: { first, _ in first })
                kind = .actionLink(linkId: link.link.id, variableValues: variableValues)
            case .attachment(let value): kind = .attachment(value.value.map({ Field.Kind.Attachment(id: $0.id, fileName: $0.fileName) }))
            case .unsupported: throw JournalError.unexpected(localizedDescription: "Cannot save the field with unsupported type.")
            }

            return Field(id: field.id, title: field.title, kind: kind)
        }

        private func encode(_ fields: [Field]) -> String {
            fields.map({
                "\($0.title): \($0.kind.content.joined(separator: ", "))"
            })
            .joined(separator: "\n")
        }
    }
}

extension NoteViewModel.EditNoteViewModel: EditFieldViewModelDelegate {
    func delete(_ viewModel: EditFieldViewModel) {
        fields.removeAll(where: { $0.id == viewModel.id })
    }

    func showDataExtractor(actionLink: ActionLink, text: String, onExtracted: @escaping ([String: String]) -> Void) {
        coordinator.showDataExtractor(actionLink: actionLink, text: text, onFill: onExtracted)
    }
}

private extension Field.Kind {
    var content: [String] {
        switch self {
        case .text(let string), .number(let string), .note(let string):
            [string]
        case .actionLink(_, let variableValues):
            variableValues.map { variable, value in "\(variable): \(value)" }
        case .attachment(let attachment):
            [attachment?.fileName ?? ""]
        case .unsupported:
            [""]
        }
    }
}
