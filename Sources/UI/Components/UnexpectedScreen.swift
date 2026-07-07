import SwiftUI

struct UnexpectedScreen<D: Hashable>: View {
    var error: JournalError

    init(_ screen: D, path: String = #file, line: Int = #line, function: String = #function) {
        let message = "Unexpected destination screen: \(screen)"
        error = .unexpected(reason: message, path: path, line: line, function: function, originalError: nil)
        log(error)
    }

    var body: some View {
        #if DEBUG
        Text(error.description)
        #else
        Text(error.localizedDescription)
        #endif
    }
}
