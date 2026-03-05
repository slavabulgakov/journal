import SwiftUI

struct TextEditorView: View {
    @Binding var text: String
    @State private var isFullscreenEditorPresented: Bool = false

    var body: some View {
        TextEditor(text: $text)
            .frame(idealHeight: 150, maxHeight: 150)
            .sheet(isPresented: $isFullscreenEditorPresented, content: {
                InputView(text: $text, isTextExpanded: $isFullscreenEditorPresented)
            })
            .overlay(alignment: .bottomTrailing) {
                Button(action: {
                    isFullscreenEditorPresented = true
                }, label: {
                    Image(systemName: "arrow.down.left.and.arrow.up.right")
                        .opacity(0.5)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                })
                .buttonStyle(.plain)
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
                            Button(action: {
                                isTextExpanded = false
                            }, label: {
                                Image(systemName: "arrow.up.right.and.arrow.down.left")
                            })
                        }
                    })
            }
        }
    }
}
