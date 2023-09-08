enum JournalError: Error {
    case unexpected
}

struct SourceLocationError<T: Error>: Error {
    let file: String
    let line: Int
    let error: T
    
    init(file: String = #file, line: Int = #line, error: T) {
        self.file = file
        self.line = line
        self.error = error
    }
}

func annotateError<T>(_ execute: @autoclosure () throws -> T, file: String = #file, line: Int = #line) throws -> T {
    do {
        return try execute()
    } catch {
        throw SourceLocationError(file: file, line: line, error: error)
    }
}
