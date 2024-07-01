import SwiftUI

final class KeyboardPickerViewModel: Identifiable, ObservableObject {
    @Published var keyboard: UIKeyboardType
    var title: String { variable }
    var id: String { variable }
    let variable: String

    init(variable: String, keyboard: UIKeyboardType) {
        self.variable = variable
        self.keyboard = keyboard
    }
}
