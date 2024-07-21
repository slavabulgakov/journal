import Foundation
import UIKit

final class TextViewModel: ObservableObject {
    var isClipboardButtonEnabled: Bool { UIPasteboard.general.hasStrings }
    var clipboardText: String { UIPasteboard.general.string ?? "" }
}
