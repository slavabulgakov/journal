import SwiftUI

final class KeyboardPickerViewModel: Identifiable, ObservableObject {
    @Published var keyboard: ActionLink.Keyboard
    var title: String { "Value \(valueNumber + 1)" }
    var id: Int { valueNumber }
    private let valueNumber: Int

    init(valueNumber: Int, keyboard: ActionLink.Keyboard) {
        self.valueNumber = valueNumber
        self.keyboard = keyboard
    }
}
