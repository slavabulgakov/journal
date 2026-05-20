func debounce(task: Task<Void, Never>?, delay: Duration, action: @escaping @Sendable () async -> Void) -> Task<Void, Never> {
    task?.cancel()
    return Task(priority: .background) {
        try? await Task.sleep(for: delay)
        guard !Task.isCancelled else { return }
        await action()
    }
}
