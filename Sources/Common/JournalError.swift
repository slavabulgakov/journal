import Foundation

enum JournalError: LocalizedError, CustomStringConvertible {
    case unexpected(localizedDescription: String? = nil, reason: String? = nil, path: String = #file, line: Int = #line, function: String = #function, originalError: Error? = nil)
    case expected(localizedDescription: String, path: String = #file, line: Int = #line, function: String = #function)

    var errorDescription: String? {
        switch self {
        case .unexpected(let localizedDescription, _, _, _, _, _):
            localizedDescription ?? "An unexpected error occurred. We are working to resolve the issue."
        case .expected(let localizedDescription, _, _, _):
            localizedDescription
        }
    }

    var description: String {
        switch self {
        case .unexpected(_, let reason, let path, let line, let function, let originalError):
            makeMessage(reason: reason ?? "JournalError.unexpected", path: path, line: line, function: function, originalError: originalError)
        case .expected(_, let path, let line, let function):
            makeMessage(reason: "JournalError.expected", path: path, line: line, function: function, originalError: nil)
        }
    }

    private func makeMessage(reason: String, path: String, line: Int, function: String, originalError: Error?) -> String {
        let file = path.split(separator: "/").map(String.init).last ?? path
        var text = "`\(reason)` in `\(function)@\(file):\(line)`"
        if let originalError {
            text += ", original error: `\(originalError)`"
        }
        return text
    }

    static func wrap<T>(
        _ execute: @autoclosure () throws -> T,
        description: LocalizedStringResource? = nil,
        path: String = #file,
        line: Int = #line,
        function: String = #function
    ) throws(JournalError) -> T {
        do {
            return try execute()
        } catch {
            let localizedDescription = description.map(String.init(localized:))
            throw Self.unexpected(
                localizedDescription: localizedDescription,
                path: path,
                line: line,
                function: function,
                originalError: error
            )
        }
    }

    static func unexpected(
        _ description: LocalizedStringResource,
        reason: String? = nil,
        path: String = #file,
        line: Int = #line,
        function: String = #function,
        originalError: Error? = nil
    ) -> Self {
        .unexpected(
            localizedDescription: String(localized: description),
            reason: reason,
            path: path,
            line: line,
            function: function,
            originalError: originalError
        )
    }

    static func expected(
        _ description: LocalizedStringResource,
        path: String = #file,
        line: Int = #line,
        function: String = #function
    ) -> Self {
        .expected(
            localizedDescription: String(localized: description),
            path: path,
            line: line,
            function: function
        )
    }
}
