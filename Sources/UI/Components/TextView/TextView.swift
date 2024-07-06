import SwiftUI

struct TextView: View {
    @Binding var text: String
    @StateObject private var viewModel = TextViewModel()
    @Binding var selectedURL: URL?
    let isEditable: Bool

    init(text: Binding<String>, selectedURL: Binding<URL?>, isEditable: Bool) {
        _text = text
        _selectedURL = selectedURL
        self.isEditable = isEditable
    }

    var body: some View {
        TextViewWrapper(
            text: $viewModel.text,
            selectedURL: $selectedURL,
            isEditable: isEditable,
            isClipboardButtonEnabled: viewModel.isClipboardButtonEnabled,
            clipboardText: { viewModel.clipboardText }
        )
        .onChange(of: viewModel.text) { text = $0 }
        .onAppear {
            viewModel.text = text
        }
    }

    @MainActor
    private struct TextViewWrapper: UIViewRepresentable {
        @Binding var text: String
        @Binding var selectedURL: URL?
        let isEditable: Bool
        let isClipboardButtonEnabled: Bool
        let clipboardText: () -> String

        func makeUIView(context: Context) -> UITextView {
            let coordinator = context.coordinator
            let textView = PlaceholderTextView()
            textView.placeholder = "The values for the Action Link will be extracted from the text entered here..."
            textView.delegate = coordinator
            textView.dataDetectorTypes = .all
            textView.inputAccessoryView = makeKeyboardToolbar(coordinator)
            textView.addGestureRecognizer(UITapGestureRecognizer(target: coordinator, action: #selector(TextViewCoordinator.textViewTap(_:))))
            textView.isEditable = isEditable
            if isEditable {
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
            coordinator.onClipboardButtonTap = {
                let text = clipboardText()
                if let selectedTextRange = textView.selectedTextRange {
                    textView.replace(selectedTextRange, withText: text)
                } else {
                    log(log: "selectedTextRange property of UITextView should not be nil", type: .error)
                }
            }
            coordinator.textView = textView

            return textView
        }

        private func makeKeyboardToolbar(_ coordinator: TextViewCoordinator) -> UIToolbar {
            let doneButton = UIBarButtonItem()
            doneButton.title = "Done"
            doneButton.style = .done
            doneButton.target = coordinator
            doneButton.action = #selector(Coordinator.doneButtonTap(_:))

            let clipboardButton = UIBarButtonItem()
            clipboardButton.image = UIImage(systemName: "clipboard")
            clipboardButton.style = .plain
            clipboardButton.target = coordinator
            clipboardButton.action = #selector(Coordinator.clipboardButtonTap(_:))
            clipboardButton.isEnabled = isClipboardButtonEnabled

            let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: self, action: nil)

            let toolbar = UIToolbar()
            toolbar.barStyle = UIBarStyle.default
            toolbar.isTranslucent = true
            toolbar.sizeToFit()
            toolbar.setItems([clipboardButton, flexSpace, doneButton], animated: false)
            toolbar.isUserInteractionEnabled = true

            return toolbar
        }

        func updateUIView(_ textView: UITextView, context: Context) {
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
    var onClipboardButtonTap: () -> Void = {}
    weak var textView: UITextView?

    func textViewDidChange(_ textView: UITextView) {
        onTextChange(textView.text)
    }

    @objc 
    func doneButtonTap(_ button: UIBarButtonItem) {
        textView?.isEditable = false
    }

    @objc
    func clipboardButtonTap(_ button: UIBarButtonItem) {
        onClipboardButtonTap()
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
    }
}
