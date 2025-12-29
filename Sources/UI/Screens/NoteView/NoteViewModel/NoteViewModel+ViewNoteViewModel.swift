import SwiftUI
import CoreData

extension NoteViewModel {
    final class ViewNoteViewModel: BaseViewModel {
        @Published var fields = [FieldViewModel]()
        var input: Data {
            didSet {
                loadFields()
            }
        }
        var datesText: LocalizedStringKey {
            "Last edited: \(edited, format: .full)\nCreated: \(created, format: .full)"
        }
        private var created: Date
        private var edited: Date
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinatorProtocol

        init(data: Data, created: Date, edited: Date, viewContext: NSManagedObjectContext, coordinator: NoteViewCoordinatorProtocol) {
            self.input = data
            self.created = created
            self.edited = edited
            self.viewContext = viewContext
            self.coordinator = coordinator
        }

        func loadFields() {
            run { () throws(JournalError) in
                fields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: input)).map({ FieldViewModel($0, viewContext: viewContext, showFile: coordinator.showFile) })
            }
        }
    }
}
