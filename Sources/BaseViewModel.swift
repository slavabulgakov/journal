import SwiftUI

class BaseViewModel: ObservableObject {
    @Published var error: Error?

    func run<T>(catching: () throws -> T) -> T? {
        do {
            return try catching()
        } catch {
            self.error = error
            if let error = error as? SourceLocationError<Error> {
                log(log: "\(error)", path: error.path, line: error.line, function: error.function, type: .error)
            }
            return nil
        }
    }
}
