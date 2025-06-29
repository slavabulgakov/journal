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
}
