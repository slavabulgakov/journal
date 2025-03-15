import SwiftUI
import CoreData

extension NoteViewModel {
    final class ViewNoteViewModel: BaseViewModel {
        @Published var title: String
        @Published var fields = [FieldViewModel]()
        var input: Data {
            didSet {
                loadFields()
            }
        }
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator

        init(title: String, data: Data, viewContext: NSManagedObjectContext, coordinator: NoteViewCoordinator) {
            self.title = title
            self.input = data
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
