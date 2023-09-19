import Foundation

enum JournalError: Error, LocalizedError {
    case unexpected
    
    var errorDescription: String? {
        switch self {
        case .unexpected:
            return "Unexpected error happened. We are solving the issue"
        }
    }
}

struct SourceLocationError<T: Error>: Error, LocalizedError {
    let file: String
    let path: String
    let line: Int
    let error: T
    
    var errorDescription: String? {
        error.localizedDescription
    }
    
    init(path: String = #file, line: Int = #line, error: T) {
        file = path.split(separator: "/").map(String.init).last ?? path
        self.path = path
        self.line = line
        self.error = error
    }
}

func annotateError<T>(_ execute: @autoclosure () throws -> T, path: String = #file, line: Int = #line) throws -> T {
    do {
        return try execute()
    } catch {
        throw SourceLocationError(path: path, line: line, error: error)
    }
}
