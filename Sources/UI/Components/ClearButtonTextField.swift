import SwiftUI

struct ClearButtonTextField: View {
    var title: LocalizedStringKey
    @Binding var text: String
    var autofocus = false
    @FocusState private var focused: Bool
    @State private var didAutofocus = false

    var body: some View {
        TextField(title, text: $text)
            .modifier(ClearButtonModifier(text: $text, focused: $focused))
            .focused($focused)
            .onAppear {
                guard autofocus, !didAutofocus else { return }
                didAutofocus = true
                focused = true
            }
    }
}
