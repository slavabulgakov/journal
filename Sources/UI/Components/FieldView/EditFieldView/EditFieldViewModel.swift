import SwiftUI
import CoreData
import PhotosUI

final class EditFieldViewModel: BaseViewModel, Identifiable {
    let viewContext: NSManagedObjectContext
    @Published var kind: Kind
    @Published var title: String
    let id: UUID
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        field: Field,
        viewContext: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) throws(JournalError) {
        self.id = field.id
        self.title = field.title
        kind = try Kind(field.kind, viewContext: viewContext)
        self.viewContext = viewContext
        self.delegate = delegate
        super.init()
    }

    init(
        kind: Kind,
        title: String,
        viewContext: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) {
        id = UUID()
        self.title = title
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

    var showImportButton: Bool {
        switch kind {
        case .actionLink:
            return true
        case .attachment, .text, .note, .number, .unsupported:
            return false
        }
    }

    func importValue() {
        Task {
            await run { () throws(JournalError) in
                switch kind {
                case .actionLink(let actionLinkValue):
                    showDataExtractor(for: actionLinkValue)
                case .attachment, .text, .note, .number, .unsupported:
                    throw JournalError.unexpected()
                }
            }
        }
    }

    private func showDataExtractor(for actionLinkValue: Kind.ActionLinkValue) {
        delegate?.showDataExtractor(actionLink: actionLinkValue.link, onExtracted: { result in
            for (variable, value) in result {
                actionLinkValue.values.first(where: { $0.variable == variable })?.value = value
            }
        })
    }
}
