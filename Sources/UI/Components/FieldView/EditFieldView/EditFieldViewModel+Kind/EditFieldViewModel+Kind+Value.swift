import UIKit

extension EditFieldViewModel.Kind {
    final class Value: Identifiable, InputWrapperViewModel {
        @Published var value: String
        let keyboard: UIKeyboardType
        let id = UUID()
        init(value: String, keyboard: UIKeyboardType = .default) {
            self.value = value
            self.keyboard = keyboard
        }
    }
}
