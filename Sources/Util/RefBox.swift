final class RefBox<T> {
    private let box: () -> T

    init(_ f: @escaping () -> T) {
        box = f
    }

    init(retain value: T) {
        box = { value }
    }

    var value: T {
        box()
    }
}
