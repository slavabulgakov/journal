import SwiftUI

struct TextEditorView: View {
    @Binding var text: String
    @State private var isEditorPresented: Bool = false

    var body: some View {
        TextEditor(text: $text)
            .backports
            .contentMargins(.bottom, 30)
            .frame(idealHeight: 150, maxHeight: 150)
            .sheet(isPresented: $isEditorPresented, content: {
                InputView(text: $text, isTextExpanded: $isEditorPresented)
            })
            .overlay(alignment: .bottomTrailing) {
                Button(action: {
                    isEditorPresented = true
                }, label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .opacity(0.3)
                        .frame(width: 40, height: 40)
                        .background(.regularMaterial, in: Circle())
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
                                Image(systemName: "arrow.down.right.and.arrow.up.left")
                            })
                        }
                    })
            }
        }
    }
}
