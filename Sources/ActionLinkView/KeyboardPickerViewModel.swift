import SwiftUI

final class KeyboardPickerViewModel: Identifiable, ObservableObject {
    let id: Int
    @Published var keyboard: ActionLink.Keyboard
    var name: String { keyboard.name }

    init(id: Int, keyboard: ActionLink.Keyboard) {
        self.keyboard = keyboard
        self.id = id
    }
}
