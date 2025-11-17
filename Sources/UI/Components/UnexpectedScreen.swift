import SwiftUI

struct UnexpectedScreen: View {
    var message: String

    init(_ screen: Screen, path: String = #file, line: Int = #line, function: String = #function) {
        message = "Unexpected destination screen: \(screen.rawValue)"
        log(.unexpected(reason: message, path: path, line: line, function: function))
    }

    var body: some View {
        #if DEBUG
        Text(message)
        #else
        EmptyView()
        #endif
    }
}
