import SwiftUI

struct UnexpectedScreen: View {
    var error: JournalError

    init(_ originalError: JournalError? = nil, path: String = #file, line: Int = #line, function: String = #function) {
        error = .unexpected(path: path, line: line, function: function, originalError: originalError)
        log(error)
    }

    init(_ screen: Screen, path: String = #file, line: Int = #line, function: String = #function) {
        let message = "Unexpected destination screen: \(screen.rawValue)"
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
