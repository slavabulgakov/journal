import SwiftUI

struct TextInput: View {
    @Binding var text: String
    private var label: Text
    private var isLabelShown: Bool
    @FocusState private var focused: Bool

    init(verbatim label: String, isLabelShown: Bool, text: Binding<String>) {
        self.label = Text(verbatim: label)
        self.isLabelShown = isLabelShown
        _text = text
    }

    init(_ label: LocalizedStringKey, isLabelShown: Bool = true, text: Binding<String>) {
        self.label = Text(label)
        self.isLabelShown = isLabelShown
        _text = text
    }

    var body: some View {
        HStack {
            if isLabelShown {
                label.lineLimit(1)
            }
            TextField(text: $text, label: { label })
                .focused($focused)
                .multilineTextAlignment(.trailing)
        }
        .modifier(ClearButtonModifier(text: $text, focused: $focused))
    }
}

#if DEBUG
#Preview {
    List {
        TextInput("label1 asdf adfa dfasd", text: .constant("text1 asdf asdfsdf dfdf "))
        TextInput("lable2", text: .constant("text2"))
        TextInput("lable3", text: .constant(""))
    }
}
#endif
