import SwiftUI
import CoreData

extension NoteViewModel {
    final class ViewNoteViewModel: BaseViewModel {
        @Published var title: String
        @Published var fields = [FieldViewModel]()
        var input: Data? {
            didSet {
                loadFields()
            }
        }
        private let context: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator

        init(title: String, data: Data? = nil, context: NSManagedObjectContext, coordinator: NoteViewCoordinator) {
            self.title = title
            self.input = data
            self.context = context
            self.coordinator = coordinator
        }

        func loadFields() {
            run {
                guard let input else {
                    fields = []
                    return
                }
                fields = try JSONDecoder().decode([Field].self, from: input).map({ FieldViewModel($0, context: context, showFile: coordinator.showFile) })
            }
        }
    }
}
