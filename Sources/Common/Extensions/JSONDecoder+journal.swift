import Foundation

extension JSONDecoder {
    var journal: JSONDecoder.Journal { .init(context: self) }

    struct Journal {
        var context: JSONDecoder

        func decode<T>(_ type: T.Type, from data: Data) throws(JournalError) -> T where T : Decodable {
            try JournalError.wrap(context.decode(type, from: data))
        }
    }
}
