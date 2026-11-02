import SwiftUI

@MainActor
class BaseViewModel: ObservableObject {
    @Published var error: JournalError?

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
        self.error = error
        log(error)
    }
}
