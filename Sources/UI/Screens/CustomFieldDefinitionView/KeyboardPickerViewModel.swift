import SwiftUI

final class KeyboardPickerViewModel: Identifiable, ObservableObject, Equatable {
    @Published var keyboard: UIKeyboardType
    var title: String { variable }
    var id: String { variable }
    let variable: String

    init(variable: String, keyboard: UIKeyboardType) {
        self.variable = variable
        self.keyboard = keyboard
    }

    static func == (lhs: KeyboardPickerViewModel, rhs: KeyboardPickerViewModel) -> Bool {
        lhs.variable == rhs.variable &&
        lhs.keyboard == rhs.keyboard
    }
}
