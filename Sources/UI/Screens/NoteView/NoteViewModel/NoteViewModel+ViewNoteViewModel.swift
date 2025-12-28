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
        var createdText: String {
            "Created: " + dateFormatter.string(from: created)
        }
        private var created: Date
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinatorProtocol
        private let dateFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateStyle = .full
            formatter.timeStyle = .medium
            return formatter
        }()

        init(data: Data, created: Date, viewContext: NSManagedObjectContext, coordinator: NoteViewCoordinatorProtocol) {
            self.input = data
            self.created = created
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
