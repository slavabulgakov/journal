import UIKit
import Combine

final class DataExtractorViewModel: ObservableObject {
    @Published var fullText: String = "This is some editable text..."
    var isClipboardButtonShown: Bool { UIPasteboard.general.hasStrings }
    private var cancellable: AnyCancellable?

    init() {
        cancellable = $fullText.sink { [weak self] text in
            self?.parse(text: text)
        }
    }

    func pasteFromClipboard() {
        fullText = UIPasteboard.general.string ?? ""
    }

    private func parse(text: String) {
        
    }
}
