import SwiftUI

struct KeyboardPickerView: View {
    @ObservedObject var viewModel: KeyboardPickerViewModel

    var body: some View {
        Picker(viewModel.title, selection: $viewModel.keyboard) {
            ForEach(UIKeyboardType.supportedKeyboards, id: \.self) { keyboard in
                Text(keyboard.name)
            }
        }
    }
}

extension UIKeyboardType {
    var name: LocalizedStringKey {
        switch self {
        case .default: "Default"
        case .asciiCapable: "ASCII characters"
        case .numbersAndPunctuation: "Numbers and punctuation"
        case .URL: "URL"
        case .numberPad: "Numeric keypad"
        case .phonePad: "Phone keypad"
        case .namePhonePad: "Name and phone keypad"
        case .emailAddress: "Email"
        case .decimalPad: "Decimal pad"
        case .twitter: "Twitter"
        case .webSearch: "Web search"
        case .asciiCapableNumberPad: "ASCII digits"
        @unknown default: "unsupported"
        }
    }

    public static var supportedKeyboards: [UIKeyboardType] {
        [
            .default,
            .asciiCapable,
            .numbersAndPunctuation,
            .URL,
            .numberPad,
            .phonePad,
            .namePhonePad,
            .emailAddress,
            .decimalPad,
            .twitter,
            .webSearch,
            .asciiCapableNumberPad
        ]
    }
}
