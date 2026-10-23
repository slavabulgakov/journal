import SwiftUI

struct ClearButtonTextField: View {
    var title: LocalizedStringKey
    @Binding var text: String
    @FocusState private var focused: Bool

    var body: some View {
        TextField(title, text: $text)
            .modifier(ClearButtonModifier(text: $text, focused: $focused))
            .focused($focused)
    }
}
