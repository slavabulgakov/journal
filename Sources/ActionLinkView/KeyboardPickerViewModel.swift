import SwiftUI

final class KeyboardPickerViewModel: Identifiable, ObservableObject {
    @Published var keyboard: UIKeyboardType
    var title: String { "Value \(valueNumber + 1)" }
    var id: Int { valueNumber }
    private let valueNumber: Int

    init(valueNumber: Int, keyboard: UIKeyboardType) {
        self.valueNumber = valueNumber
        self.keyboard = keyboard
    }
}
