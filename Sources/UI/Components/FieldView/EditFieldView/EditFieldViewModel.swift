import SwiftUI
import CoreData
import PhotosUI

final class EditFieldViewModel: BaseViewModel, Identifiable {
    let externalContent: ExternalContent
    let viewContext: NSManagedObjectContext
    @Published var kind: Kind
    @Published var title: String
    let id: UUID
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        externalContent: ExternalContent,
        field: Field,
        viewContext: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) throws(JournalError) {
        self.externalContent = externalContent
        self.id = field.id
        self.title = field.title
        kind = try Kind(field.kind, viewContext: viewContext)
        self.viewContext = viewContext
        self.delegate = delegate
        super.init()
    }

    init(
        externalContent: ExternalContent,
        kind: Kind,
        title: String,
        viewContext: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) {
        id = UUID()
        self.title = title
        self.externalContent = externalContent
        self.kind = kind
        self.viewContext = viewContext
        self.delegate = delegate
        super.init()
    }

    func delete() {
        if case .attachment(let value) = kind, let attachment = value.value {
            viewContext.delete(attachment)
        }
        delegate?.delete(self)
    }

    var isPasteButtonShown: Bool {
        switch kind {
        case .actionLink(let link):
            return isPasteButtonShown(for: link) && externalContent.hasContentConforming(TextRequest())
        case .attachment:
            return externalContent.hasContentConforming(FilesRequest())
        case .text, .note:
            return externalContent.hasContentConforming(TextRequest())
        case .number, .unsupported:
            return false
        }
    }

    private func isPasteButtonShown(for link: Kind.ActionLinkValue) -> Bool {
        let regexes = Set(link.link.regexes.flatMap(\.namedCapturingGroup))
        let schemes = link.link.schemes.flatMap(\.urlPattern.variables)
        return regexes.intersection(schemes).count > 0
    }

    func paste() {
        Task {
            await run { () throws(JournalError) in
                switch kind {
                case .actionLink(let actionLinkValue):
                    let text = try await externalContent.load(TextRequest())
                    showDataExtractor(for: actionLinkValue, text: text)
                case .attachment(let value):
                    let content = try await externalContent.load(FilesRequest())
                    value.addAttachment(content)
                case .text(let valueViewMode), .note(let valueViewMode):
                    valueViewMode.value = try await externalContent.load(TextRequest())
                case .number, .unsupported:
                    return
                }
            }
        }
    }

    private func showDataExtractor(for actionLinkValue: Kind.ActionLinkValue, text: String) {
        delegate?.showDataExtractor(actionLink: actionLinkValue.link, text: text, onExtracted: { result in
            for (variable, value) in result {
                actionLinkValue.values.first(where: { $0.variable == variable })?.value = value
            }
        })
    }
}
