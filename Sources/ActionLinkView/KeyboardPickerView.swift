import SwiftUI

struct KeyboardPickerView: View {
    @ObservedObject var viewModel: KeyboardPickerViewModel
    @State private var actionSheetIsShown = false

    var body: some View {
        Picker(viewModel.title, selection: $viewModel.keyboard) {
            ForEach(ActionLink.Keyboard.allCases, id: \.self) { keyboard in
                Text(keyboard.name)
            }
        }
    }
}
