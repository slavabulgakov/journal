import SwiftUI
import CoreData

final class NoteViewModel: BaseViewModel {
    @Published var mode: Mode
    @Published var text = ""
    var navigationBarBackButtonHidden: Bool { strategy.isCancelButtonShown }
    var isCancelButtonShown: Bool { strategy.isCancelButtonShown }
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
