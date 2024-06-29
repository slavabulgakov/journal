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
                if viewModel.isClipboardButtonShown {
                    Button(action: viewModel.pasteFromClipboard, label: { Image(systemName: "clipboard") })
                }
                Spacer()
                Button(action: viewModel.toggleEdit, label: { Image(systemName: viewModel.isEditable ? "book" : "pencil") })
            }
            TextViewWrapper(
                isEditable: $viewModel.isEditable,
                text: $viewModel.text,
                selectedURL: $selectedURL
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
        private let textViewDelegate = TextViewDelegate()

        func makeUIView(context: Context) -> UITextView {
            textViewDelegate.onTextChange = { changedText in
                text = changedText
            }
            textViewDelegate.onTapOnLink = {
                selectedURL = $0
            }
            let textView = UITextView()
            textView.delegate = textViewDelegate
            textView.dataDetectorTypes = .all
            return textView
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
    }
}

private final class TextViewDelegate: NSObject, UITextViewDelegate {
    var onTextChange: (String) -> Void = { _ in }
    var onTapOnLink: (URL) -> Void = { _ in }

    func textViewDidChange(_ textView: UITextView) {
        onTextChange(textView.text)
    }

    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        if interaction == .invokeDefaultAction {
            onTapOnLink(URL)
        }
        return false
    }
}
