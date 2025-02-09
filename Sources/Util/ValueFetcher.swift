final class ValueFetcher<T> {
    private let fetch: () throws -> T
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
                    throw error
                }
            }
        }
    }

    init(_ fetch: @escaping () throws -> T) {
        self.fetch = fetch
    }
}
