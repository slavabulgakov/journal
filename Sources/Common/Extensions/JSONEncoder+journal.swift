import Foundation

extension JSONEncoder {
    var journal: JSONEncoder.Journal { .init(context: self) }

    struct Journal {
        var context: JSONEncoder

        func encode<T>(_ value: T, path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) -> Data where T : Encodable {
            try JournalError.wrap(context.encode(value), path: path, line: line, function: function)
        }
    }
}
