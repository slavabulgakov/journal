import SwiftUI

struct KeyboardPickerView: View {
    @ObservedObject var viewModel: KeyboardPickerViewModel
    @State private var actionSheetIsShown = false

    var body: some View {
        Picker(viewModel.title, selection: $viewModel.keyboard) {
            ForEach(UIKeyboardType.allCases, id: \.self) { keyboard in
                Text(keyboard.name)
            }
        }
    }
}

extension UIKeyboardType: CaseIterable {
    var name: String {
        switch self {
        case .default: "default"
        case .asciiCapable: "asciiCapable"
        case .numbersAndPunctuation: "numbersAndPunctuation"
        case .URL: "URL"
        case .numberPad: "numberPad"
        case .phonePad: "phonePad"
        case .namePhonePad: "namePhonePad"
        case .emailAddress: "emailAddress"
        case .decimalPad: "decimalPad"
        case .twitter: "twitter"
        case .webSearch: "webSearch"
        case .asciiCapableNumberPad: "asciiCapableNumberPad"
        @unknown default: "unsupported"
        }
    }

    public static var allCases: [UIKeyboardType] {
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
