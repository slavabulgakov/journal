import SwiftUI
import CoreData

final class NoteViewModel: BaseViewModel {
    @Published var mode: Mode
    @Published var text = ""
    @Published var showDeleteAlert = false
    @Published var shouldDismiss: Bool = false
    var navigationBarBackButtonHidden: Bool { strategy.isCancelButtonShown }
    var isCancelButtonShown: Bool { strategy.isCancelButtonShown }
    var isDeleteButtonShown: Bool { strategy.isDeleteButtonShown }
    var isRecoverButtonShown: Bool { strategy.isTrashed }
    var isMoveButtonShown: Bool { strategy.isMoveButtonShown }
    var isMoreMenuShown: Bool { isRecoverButtonShown || isMoveButtonShown || isDeleteButtonShown }
    var isEditMode: Bool { mode.isEditMode }
    private let strategy: NoteStrategy

    init(_ strategy: NoteStrategy) {
        self.strategy = strategy
        mode = strategy.mode.value
        super.init()
        strategy.mode.assign(to: &$mode)
    }

    func save() {
        run { () throws(JournalError) in
            try strategy.save()
        }
    }

    func delete() {
        run { () throws(JournalError) in
            if strategy.isTrashed {
                showDeleteAlert = true
            } else {
                try strategy.moveToTrash()
                shouldDismiss = true
            }
        }
    }

    func deleteConfirmed() {
        run { () throws(JournalError) in
            try strategy.delete()
            shouldDismiss = true
        }
    }

    func recover() {
        run { () throws(JournalError) in
            try strategy.recover()
            shouldDismiss = true
        }
    }

    func move() {
        strategy.move()
    }

    func edit() {
        strategy.edit()
    }
    
    func cancel() {
        strategy.cancel()
    }

    func addTextField() {
        run { () throws(JournalError) in
            let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return }
            try strategy.addTextField(text)
            self.text = ""
        }
    }

    func trackSeenEvent() {
        strategy.trackSeenEvent()
    }
}
