import SwiftUI
import CoreData
import Combine

final class NoteViewModel: BaseViewModel {
    @Published var title: String
    @Published var isEditMode: Bool = false
    @Published var editFields = [EditFieldViewModel]()
    @Published var fields = [FieldViewModel]()
    var navigationBarBackButtonHidden: Bool { isEditMode }
    private let context: NSManagedObjectContext
    private let operation: NoteViewModelOperation

    @MainActor
    init(context: NSManagedObjectContext, operation: NoteViewModelOperation) {
        self.context = context
        title = operation.title
        self.operation = operation
        super.init()
        operation.isEditMode.assign(to: &$isEditMode)
        operation.noteDidUpdate = { [weak self] in
            self?.noteDidUpdate()
        }
    }

    @MainActor
    private func noteDidUpdate() {
        title = operation.title
        loadFields()
    }

    @MainActor
    func add() {
        editFields.append(EditFieldViewModel(context: context, addActionLink: operation.addActionLink, delete: { [weak self] in
            self?.delete(item: $0)
        }))
    }

    @MainActor
    func save() {
        run {
            let note = operation.save()
            note.change(title: title, data: try makeData())
            if context.hasChanges {
                try context.save()
            }
        }
    }

    @MainActor
    func edit() {
        operation.edit()
    }
    
    @MainActor
    func cancel() {
        if context.hasChanges {
            context.rollback()
        }
        loadFields()
        operation.cancel()
    }

    @MainActor
    func loadFields() {
        run {
            guard let data = operation.data else {
                fields = []
                return
            }
            fields = try JSONDecoder().decode([Field].self, from: data).map({ FieldViewModel($0, context: context, showFile: operation.showFile) })
        }
    }

    @MainActor
    func loadEditFields() {
        run {
            guard let data = operation.data else {
                editFields = []
                return
            }
            editFields = try JSONDecoder().decode([Field].self, from: data).map({
                try EditFieldViewModel(
                    field: $0,
                    context: context,
                    addActionLink: operation.addActionLink,
                    delete: { [weak self] in
                        self?.delete(item: $0)
                    }
                )
            })
        }
    }

    private func delete(item: EditFieldViewModel) {
        editFields.removeAll(where: { $0.id == item.id })
    }

    private func makeData() throws -> Data {
        try JSONEncoder().encode(editFields.map(Field.init))
    }
}
