import SwiftUI
import CoreData

extension NoteViewModel {
    final class EditNoteViewModel: BaseViewModel {
        @Published var title: String
        @Published var editFields = [EditFieldViewModel]()
        var input: Data? {
            didSet {
                loadEditFields()
            }
        }
        var output: Data {
            get throws {
                try JSONEncoder().encode(editFields.map(Field.init))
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

        func loadEditFields() {
            run {
                guard let input else {
                    editFields = []
                    return
                }
                editFields = try JSONDecoder().decode([Field].self, from: input).map({
                    try EditFieldViewModel(
                        field: $0,
                        context: context,
                        addActionLink: coordinator.addActionLink,
                        delete: { [weak self] in
                            self?.delete(item: $0)
                        }
                    )
                })
            }
        }

        func add() {
            editFields.append(EditFieldViewModel(context: context, addActionLink: coordinator.addActionLink, delete: { [weak self] in
                self?.delete(item: $0)
            }))
        }

        private func delete(item: EditFieldViewModel) {
            editFields.removeAll(where: { $0.id == item.id })
        }
    }
}
