final class ValueFetcher<T> {
    private let fetch: () throws -> T
    private let path: String
    private let line: Int
    private let function: String
    private var _value: Result<T, Error>?
    var value: T {
        get throws {
            switch _value {
            case .success(let success):
                return success
            case .failure(let failure):
                throw failure
            case nil:
                do {
                    let result = try fetch()
                    _value = .success(result)
                    return result
                } catch {
                    _value = .failure(error)
                    assertionFailure()
                    throw SourceLocationError(path: path, line: line, function: function, error: error)
                }
            }
        }
    }

    init(_ fetch: @escaping () throws -> T, path: String = #file, line: Int = #line, function: String = #function) {
        self.fetch = fetch
        self.path = path
        self.line = line
        self.function = function
    }
}
