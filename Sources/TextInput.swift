import SwiftUI

struct TextInput: View {
    @Binding var text: String
    private var label = ""
    @State private var isEditing = false
    
    init(_ label: String = "", text: Binding<String>) {
        self.label = label
        _text = text
    }
    
    var body: some View {
        HStack {
            Text(label).lineLimit(1)
            TextField(label, text: $text, onEditingChanged: { isEditing = $0 }).multilineTextAlignment(.trailing)
            if isEditing && !text.isEmpty {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        text = ""
                    }
                }, label: { Image(systemName: "xmark.circle.fill").resizable() })
                .frame(width: 14, height: 14)
                .buttonStyle(.plain)
                .foregroundColor(.gray)
            }
        }
    }
}

#if DEBUG
struct TextInput_Previews: PreviewProvider {
    static var previews: some View {
        List {
            TextInput("label1 asdf adfa dfasd", text: .constant("text1 asdf asdfsdf dfdf "))
            TextInput("lable2", text: .constant("text2"))
            TextInput("lable3", text: .constant(""))
        }
    }
}
#endif
