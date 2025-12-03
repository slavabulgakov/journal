import SwiftUI

@MainActor
class BaseViewModel: ObservableObject {
    @Published var error: Error?

    func run<T>(catching: () throws(JournalError) -> T) -> T? {
        do {
            return try catching()
        } catch {
            show(error)
            return nil
        }
    }

    func run<T: Sendable>(catching: () async throws(JournalError) -> T) async -> T? {
        do {
            return try await catching()
        } catch {
            show(error)
            return nil
        }
    }

    private func show(_ error: JournalError) {
        /*
         Wrap in DispatchQueue.main.async to get rid of the warning:
         Publishing changes from within view updates is not allowed, this will cause undefined behavior.
         I am not sure this is the right approach, but I don't know a better way yet.
         */
        DispatchQueue.main.async {
            self.error = error
        }
        log(error)
    }
}
