import SwiftUI

struct TextEditorView: View {
    @Binding var text: String
    @State private var isFullsceenEditorPresented: Bool = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TextEditor(text: $text)
                .frame(idealHeight: 150, maxHeight: 150)
                .sheet(isPresented: $isFullsceenEditorPresented, content: {
                    InputView(text: $text, isTextExpanded: $isFullsceenEditorPresented)
                })
            Button(action: {
                isFullsceenEditorPresented = true
            }, label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
            })
            .buttonStyle(.bordered)
        }
    }

    struct InputView: View {
        @Binding var text: String
        @Binding var isTextExpanded: Bool
        @FocusState private var isTextEditorFocused: Bool

        var body: some View {
            NavigationStack {
                TextEditor(text: $text)
                    .focused($isTextEditorFocused)
                    .onAppear {
                        isTextEditorFocused = true
                    }
                    .toolbar(content: {
                        ToolbarItem(placement: .automatic) {
                            Button("Done", action: { isTextExpanded = false })
                        }
                    })
            }
        }
    }
}
