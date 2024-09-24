import SwiftUI
import CoreData
import PhotosUI

final class EditFieldViewModel: BaseViewModel, Identifiable {
    let externalContent: ExternalContent
    let context: NSManagedObjectContext
    @Published var kind: Kind
    @Published var title: String
    let id: UUID
    var color: Color {
        switch kind {
        case .text, .number, .note, .actionLink, .attachment:
            return .blue
        case .unsupported:
            return .red
        }
    }
    static func fetchAllKinds(_ context: NSManagedObjectContext) -> [Kind] {
        let fetchRequest = ActionLink.makeDefaultFetchRequest()
        let entities = (try? context.fetch(fetchRequest)) ?? []
        let array = [
            .text(.init(value: "")),
            .number(.init(value: "")),
            .note(.init(value: "")),
            .attachment(.init(context: context, attachment: nil))
        ] + entities.map({ Kind.actionLink(.init(link: $0, values: [])) })
        return array
    }
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        externalContent: ExternalContent,
        field: Field,
        context: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) throws {
        self.externalContent = externalContent
        self.id = field.id
        self.title = field.title
        kind = try Kind(field.kind, context: context)
        self.context = context
        self.delegate = delegate
        super.init()
    }

    init(externalContent: ExternalContent, context: NSManagedObjectContext, delegate: EditFieldViewModelDelegate, kind: Kind) {
        self.externalContent = externalContent
        self.id = UUID()
        self.title = kind.description
        self.kind = kind
        self.context = context
        self.delegate = delegate
        super.init()
    }

    func delete() {
        if case .attachment(let value) = kind, let attachment = value.value {
            context.delete(attachment)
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
            switch kind {
            case .actionLink(let actionLinkValue):
                let text = await externalContent.load(TextRequest())
                showDataExtractor(for: actionLinkValue, text: text)
            case .attachment(let value):
                let content = await externalContent.load(FilesRequest())
                value.addAttachment(content.map(Result.success) ?? .failure(JournalError.unexpected()))
            case .text(let valueViewMode), .note(let valueViewMode):
                valueViewMode.value = await externalContent.load(TextRequest())
            case .number, .unsupported:
                return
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
