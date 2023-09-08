import SwiftUI

class BaseViewModel: ObservableObject {
    @Published var error: Error?

    func run<T>(catching: () throws -> T) -> T? {
        do {
            return try catching()
        } catch {
            self.error = error
            if let error = error as? SourceLocationError<Error> {
                log(log: "\(error.file):\(error.line) \(error)", type: .error)
            }
            return nil
        }
    }
}
