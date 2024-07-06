import Foundation
import SwiftUI
import UIKit

final class TextViewModel: ObservableObject {
    var isClipboardButtonEnabled: Bool { UIPasteboard.general.hasStrings }
    @Published var text: String = ""

    func pasteFromClipboard() {
        text = UIPasteboard.general.string ?? ""
    }
}
