import SwiftUI

struct TextView: View {
    @Binding var text: String
    @Binding var selectedURL: URL?
    @Binding var isEditing: Bool
    @State var width: CGFloat = 0

    init(text: Binding<String>, selectedURL: Binding<URL?>, isEditing: Binding<Bool>) {
        _text = text
        _selectedURL = selectedURL
        _isEditing = isEditing
    }

    var body: some View {
        TextViewWrapper(text: $text, selectedURL: $selectedURL, isEditing: $isEditing, width: width)
            .background(GeometryReader { geometry in
                Color.clear
                    .preference(key: WidthKey.self, value: geometry.size.width)
                    .onPreferenceChange(WidthKey.self) { value in
                        width = value
                    }
            })
    }

    private enum WidthKey: PreferenceKey {
        static let defaultValue: CGFloat = 0
        static func reduce(value _: inout CGFloat, nextValue _: () -> CGFloat) {
            // Only use the first value
        }
    }

    private struct TextViewWrapper: UIViewRepresentable {
        @Binding var text: String
        @Binding var selectedURL: URL?
        @Binding var isEditing: Bool
        let width: CGFloat

        func makeUIView(context: Context) -> PlaceholderTextView {
            let coordinator = context.coordinator
            let textView = PlaceholderTextView()
            textView.placeholder = "The values for the Action Link will be extracted from the text entered here..."
            textView.delegate = coordinator
            textView.dataDetectorTypes = .all
            textView.inputAccessoryView = makeKeyboardToolbar(coordinator)
            textView.addGestureRecognizer(UITapGestureRecognizer(target: coordinator, action: #selector(TextViewCoordinator.textViewTap(_:))))
            textView.isEditable = isEditing
            if isEditing {
                textView.becomeFirstResponder()
            } else {
                textView.resignFirstResponder()
            }

            coordinator.onTextChange = { changedText in
                text = changedText
            }
            coordinator.onTapOnLink = {
                selectedURL = $0
            }
            coordinator.onEditingStateChanged = { isEditing in
                self.isEditing = isEditing
            }
            coordinator.textView = textView

            return textView
        }

        private func makeKeyboardToolbar(_ coordinator: TextViewCoordinator) -> UIToolbar {
            let doneButton = UIBarButtonItem()
            doneButton.title = "Done"
            doneButton.style = .done
            doneButton.target = coordinator
            doneButton.action = #selector(Coordinator.doneButtonTap)

            let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: self, action: nil)

            let toolbar = UIToolbar()
            toolbar.barStyle = UIBarStyle.default
            toolbar.isTranslucent = true
            toolbar.sizeToFit()
            toolbar.setItems([flexSpace, doneButton], animated: false)
            toolbar.isUserInteractionEnabled = true

            return toolbar
        }

        func updateUIView(_ textView: PlaceholderTextView, context: Context) {
            if textView.width != width {
                textView.width = width
            }
            if textView.text != text {
                textView.text = text
            }
        }

        func makeCoordinator() -> TextViewCoordinator {
            Coordinator()
        }
    }
}

private final class TextViewCoordinator: NSObject, UITextViewDelegate {
    var onTextChange: (String) -> Void = { _ in }
    var onTapOnLink: (URL) -> Void = { _ in }
    var onEditingStateChanged: (Bool) -> Void = { _ in }
    weak var textView: UITextView?

    func textViewDidChange(_ textView: UITextView) {
        onTextChange(textView.text)
    }

    @objc 
    func doneButtonTap() {
        textView?.isEditable = false
        onEditingStateChanged(false)
    }

    @objc
    func textViewTap(_ recognizer: UITapGestureRecognizer) {
        // Copied from https://medium.com/@bokhary/clickable-and-editable-uitextview-8f7c8649a3f0
        guard let textView = recognizer.view as? UITextView else {
            return
        }
        let layoutManager = textView.layoutManager
        var location = recognizer.location(in: textView)
        location.x -= textView.textContainerInset.left
        location.y -= textView.textContainerInset.top

        let glyphIndex = textView.layoutManager.glyphIndex(for: location, in: textView.textContainer, fractionOfDistanceThroughGlyph: nil)
        let glyphRect = layoutManager.boundingRect(forGlyphRange: NSRange(location: glyphIndex, length: 1), in: textView.textContainer)

        if glyphRect.contains(location) {
            let characterIndex = layoutManager.characterIndexForGlyph(at: glyphIndex)
            let attributeName = NSAttributedString.Key.link
            let attributeValue = textView.textStorage.attribute(attributeName, at: characterIndex, effectiveRange: nil)
            if let url = attributeValue as? URL {
                onTapOnLink(url)
            } else {
                placeCursor(textView, location: location)
                changeTextViewToEditableState(textView)
            }
        } else {
            changeTextViewToEditableState(textView)
        }
    }

    private func placeCursor(_ textView: UITextView, location: CGPoint) {
        guard let tapPosition = textView.closestPosition(to: location) else { return }
        let range = textView.textRange(from: tapPosition, to: tapPosition)

        if let start = range?.start, let end = range?.end {
            let loc = textView.offset(from: textView.beginningOfDocument, to: tapPosition)
            let length = textView.offset(from: start, to: end)
            textView.selectedRange = NSMakeRange(loc, length)
        }
    }

    private func changeTextViewToEditableState(_ textView: UITextView) {
        textView.isEditable = true
        textView.becomeFirstResponder()
        onEditingStateChanged(true)
    }
}
