final class Debouncer {
    private var task: Task<Void, Never>?

    func schedule(
        delay: Duration,
        action: @escaping @Sendable () async -> Void
    ) {
        task?.cancel()
        task = Task {
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            await action()
        }
    }
}
