import SwiftUI
import CoreData
import Combine

final class NoteViewModel: BaseViewModel {
    @Published var mode: Mode
    var title: String { mode.title }
    var navigationBarBackButtonHidden: Bool {
        mode.isEditMode
    }
    private let operation: NoteViewModelOperation

    @MainActor
    init(operation: NoteViewModelOperation) {
        self.operation = operation
        mode = operation.mode.value
        super.init()
        operation.mode.assign(to: &$mode)
    }

    @MainActor
    func save() {
        run {
            try operation.save()
        }
    }

    @MainActor
    func edit() {
        operation.edit()
    }
    
    @MainActor
    func cancel() {
        operation.cancel()
    }
}
