import SwiftUI

struct TextView: View {
    @Binding var text: String
    @StateObject private var viewModel = TextViewModel()
    @Binding var selectedURL: URL?

    init(text: Binding<String>, selectedURL: Binding<URL?>) {
        _text = text
        _selectedURL = selectedURL
    }

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button(action: viewModel.toggleEdit, label: { Image(systemName: viewModel.isEditable ? "book" : "pencil") })
            }
            TextViewWrapper(
                isEditable: $viewModel.isEditable,
                text: $viewModel.text,
                selectedURL: $selectedURL,
                isClipboardButtonEnabled: viewModel.isClipboardButtonEnabled,
                onClipboardButtonTap: viewModel.pasteFromClipboard
            )
        }
        .onChange(of: viewModel.text) { text = $0 }
        .onAppear {
            viewModel.text = text
        }
    }

    @MainActor
    private struct TextViewWrapper: UIViewRepresentable {
        @Binding var isEditable: Bool
        @Binding var text: String
        @Binding var selectedURL: URL?
        let isClipboardButtonEnabled: Bool
        let onClipboardButtonTap: () -> Void

        func makeUIView(context: Context) -> UITextView {
            let coordinator = context.coordinator
            coordinator.onTextChange = { changedText in
                text = changedText
            }
            coordinator.onTapOnLink = {
                selectedURL = $0
            }
            coordinator.onDone = {
                isEditable = false
            }
            coordinator.onClipboardButtonTap = onClipboardButtonTap
            let textView = UITextView()
            textView.delegate = coordinator
            textView.dataDetectorTypes = .all
            textView.inputAccessoryView = makeKeyboardToolbar(coordinator)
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
            textView.isEditable = isEditable
            if textView.text != text {
                textView.text = text
            }

            if isEditable {
                textView.becomeFirstResponder()
            } else {
                textView.resignFirstResponder()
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
    var onDone: () -> Void = {}
    var onClipboardButtonTap: () -> Void = {}

    func textViewDidChange(_ textView: UITextView) {
        onTextChange(textView.text)
    }

    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        if interaction == .invokeDefaultAction {
            onTapOnLink(URL)
        }
        return false
    }

    @objc 
    func doneButtonTap(_ button: UIBarButtonItem) {
        onDone()
    }

    @objc
    func clipboardButtonTap(_ button: UIBarButtonItem) {
        onClipboardButtonTap()
    }
}
