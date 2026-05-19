import Foundation

func debounce(task: inout Task<Void, Never>?, delay: Duration, action: @escaping @Sendable () async -> Void) {
    task?.cancel()
    task = Task {
        try? await Task.sleep(for: delay)
        guard !Task.isCancelled else { return }
        await action()
    }
}
