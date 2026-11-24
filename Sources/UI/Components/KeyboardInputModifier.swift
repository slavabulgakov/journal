import SwiftUI

struct KeyboardInputModifier: ViewModifier {
    @Binding var text: String
    var add: (() -> Void)
    var minInputHeight: CGFloat = 50
    var padding: CGFloat = 6
    @State private var showButton: Bool = false

    func body(content: Content) -> some View {
        content
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                HStack(alignment: .bottom) {
                    DynamicTextEditor(text: $text)
                        .frame(minHeight: minInputHeight)
                    if showButton {
                        makeButton()
                    }
                }
                .padding([.leading, .trailing], padding)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 25))
                .shadow(color: Color(.systemGray4), radius: 5)
                .padding()
            }
            .onChange(of: text) { text in
                withAnimation(.default.speed(3)) {
                    updateButtonVisibility(text)
                }
            }
            .onAppear {
                updateButtonVisibility(text)
            }
    }

    private func updateButtonVisibility(_ text: String) {
        showButton = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func makeButton() -> some View {
        Button(action: { add() }, label: {
            Image(systemName: "plus")
                .tint(.white)
        })
        .frame(width: minInputHeight, height: 38)
        .background(.tint)
        .clipShape(RoundedRectangle(cornerRadius: 19))
        .padding([.top, .bottom], padding)
        .transition(
            .move(edge: .trailing)
            .combined(with: .scale)
            .combined(with: .opacity)
        )
        .accessibilityLabel("Adding a new text field")
    }
}

private struct DynamicTextEditor: View {
    @State private var height: CGFloat = 0
    @Binding var text: String

    var body: some View {
        UnderlyingDynamicTextEditor(text: $text, dynamicHeight: $height, maxHeight: 150)
            .frame(height: height)
    }
}

private struct UnderlyingDynamicTextEditor: UIViewRepresentable {
    @Binding var text: String
    @Binding var dynamicHeight: CGFloat
    var maxHeight: CGFloat

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.font = UIFont.preferredFont(forTextStyle: .subheadline)
        textView.delegate = context.coordinator
        textView.accessibilityLabel = "Add text field"
        textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        context.coordinator.frameObservation = textView.observe(\.frame, options: .new) { _, _ in
            MainActor.assumeIsolated {
                textView.textHeight($dynamicHeight, max: maxHeight)
            }
        }

        let placeholderLabel = makePlaceholderLabel(textView.font)
        textView.addSubview(placeholderLabel)
        NSLayoutConstraint.activate([
            placeholderLabel.centerYAnchor.constraint(
                equalTo: textView.centerYAnchor,
            ),
            placeholderLabel.leadingAnchor.constraint(
                equalTo: textView.leadingAnchor,
                constant: 6
            )
        ])
        context.coordinator.placeholderLabel = placeholderLabel
        textView.enableScrollIfTextHeightExceeds(max: maxHeight)
        textView.textHeight($dynamicHeight, max: maxHeight)
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
        uiView.enableScrollIfTextHeightExceeds(max: maxHeight)
        uiView.textHeight($dynamicHeight, max: maxHeight)
        context.coordinator.placeholderLabel?.isHidden = !text.isEmpty
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, height: $dynamicHeight, maxHeight: maxHeight)
    }

    private func makePlaceholderLabel(_ font: UIFont?) -> UILabel {
        let placeholder = UILabel()
        placeholder.text = String(localized: "Add text field") 
        placeholder.textColor = .placeholderText
        placeholder.font = font
        placeholder.translatesAutoresizingMaskIntoConstraints = false
        placeholder.isAccessibilityElement = false
        return placeholder
    }

    class Coordinator: NSObject, UITextViewDelegate {
        var text: Binding<String>
        var height: Binding<CGFloat>
        var maxHeight: CGFloat
        weak var placeholderLabel: UILabel?
        var frameObservation: NSKeyValueObservation?

        init(text: Binding<String>, height: Binding<CGFloat>, maxHeight: CGFloat) {
            self.text = text
            self.height = height
            self.maxHeight = maxHeight
        }

        func textViewDidChange(_ textView: UITextView) {
            DispatchQueue.main.async {
                self.text.wrappedValue = textView.text
            }
            textView.textHeight(height, max: maxHeight)
            placeholderLabel?.isHidden = !textView.text.isEmpty
        }
    }
}

private extension UITextView {
    func textHeight(_ result: Binding<CGFloat>, max: CGFloat) {
        DispatchQueue.main.async {
            result.wrappedValue = min(self.height, max)
        }
    }

    func enableScrollIfTextHeightExceeds(max: CGFloat) {
        isScrollEnabled = height >= max
    }

    private var height: CGFloat {
        sizeThatFits(CGSize(width: bounds.width, height: .greatestFiniteMagnitude)).height
    }
}

#if DEBUG
struct ContentView: View {
    // periphery:ignore
    @State private var text = ""

    var body: some View {
        List {
            ForEach(0..<30) { _ in Text("Hello") }
        }
        .modifier(KeyboardInputModifier(text: $text, add: {}))
    }
}

#Preview {
    ContentView()
}
#endif
