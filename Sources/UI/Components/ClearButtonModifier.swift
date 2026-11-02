import SwiftUI

struct ClearButtonModifier: ViewModifier {
    @Binding var text: String
    @FocusState.Binding var focused: Bool

    func body(content: Content) -> some View {
        HStack {
            content
            if focused && !text.isEmpty {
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
