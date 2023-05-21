import SwiftUI

class BaseViewModel: ObservableObject {
    @Published var error: Error?

    func run<T>(catching: () throws -> T) -> T? {
        do {
            return try catching()
        } catch {
            self.error = error
            return nil
        }
    }
}
