struct AutoCancel: ~Copyable {
    var onCancel: () -> Void

    // periphery:ignore
    consuming func cancel() {
        _ = consume self
    }

    deinit {
        onCancel()
    }
}
