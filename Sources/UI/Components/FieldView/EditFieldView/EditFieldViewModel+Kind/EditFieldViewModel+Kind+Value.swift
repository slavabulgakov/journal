import UIKit

extension EditFieldViewModel.Kind {
    final class Value: Identifiable, InputWrapperViewModel {
        @Published var value: String
        let keyboard: UIKeyboardType
        let id = UUID()
        let variable: String
        
        init(variable: String = "", value: String, keyboard: UIKeyboardType = .default) {
            self.variable = variable
            self.value = value
            self.keyboard = keyboard
        }
    }
}
