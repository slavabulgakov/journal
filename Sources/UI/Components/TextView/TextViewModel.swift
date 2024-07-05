import Foundation
import SwiftUI
import UIKit

final class TextViewModel: ObservableObject {
    var isClipboardButtonEnabled: Bool { UIPasteboard.general.hasStrings }
    @Published var text: String = ""
    @Published var focused: Bool = true
    @Published var isEditable = false {
        didSet {
            if !isEditable {
                focused = false
            }
        }
    }

    func pasteFromClipboard() {
        text = UIPasteboard.general.string ?? ""
    }

    func toggleEdit() {
        isEditable.toggle()
    }
}
