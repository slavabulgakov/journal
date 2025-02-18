import SwiftUI
import CoreData

final class NoteViewModel: BaseViewModel {
    @Published var mode: Mode
    var title: String { mode.title }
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
}
