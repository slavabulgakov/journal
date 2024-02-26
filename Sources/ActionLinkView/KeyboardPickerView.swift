import SwiftUI

struct KeyboardPickerView: View {
    @ObservedObject var viewModel: KeyboardPickerViewModel
    @State private var actionSheetIsShown = false

    var body: some View {
        Button(viewModel.name, action: {
            actionSheetIsShown = true
        }).confirmationDialog("Select", isPresented: $actionSheetIsShown) {
            ForEach(ActionLink.Keyboard.allCases, id: \.self) { keyboard in
                Button(keyboard.name) {
                    viewModel.keyboard = keyboard
                }
            }
        }
    }
}
