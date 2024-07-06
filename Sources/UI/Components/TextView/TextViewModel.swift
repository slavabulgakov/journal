import Foundation
import SwiftUI
import UIKit

final class TextViewModel: ObservableObject {
    var isClipboardButtonEnabled: Bool { UIPasteboard.general.hasStrings }
    var clipboardText: String { UIPasteboard.general.string ?? "" }
    @Published var text: String = ""
}
