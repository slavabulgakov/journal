import SwiftUI
import CoreData

final class NoteViewModel: BaseViewModel {
    @Published var mode: Mode
    var title: String { mode.title }
    var navigationBarBackButtonHidden: Bool { strategy.isCancelButtonShown }
    var isCancelButtonShown: Bool { strategy.isCancelButtonShown }
    var isEditMode: Bool { mode.isEditMode }
    private let strategy: NoteStrategy

    @MainActor
    init(_ strategy: NoteStrategy) {
        self.strategy = strategy
        mode = strategy.mode.value
        super.init()
        strategy.mode.assign(to: &$mode)
    }

    @MainActor
    func save() {
        run {
            try strategy.save()
        }
    }

    @MainActor
    func edit() {
        strategy.edit()
    }
    
    @MainActor
    func cancel() {
        strategy.cancel()
    }
}
