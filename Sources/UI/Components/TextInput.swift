import SwiftUI

struct TextInput: View {
    @Binding var text: String
    private var label: Text
    @FocusState private var focused: Bool

    init(verbatim label: String, text: Binding<String>) {
        self.label = Text(verbatim: label)
        _text = text
    }

    init(_ label: LocalizedStringKey = "", text: Binding<String>) {
        self.label = Text(label)
        _text = text
    }

    var body: some View {
        HStack {
            label.lineLimit(1)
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
