public final class RefBox<T> {
    private let box: () -> T

    public init(_ f: @escaping () -> T) {
        box = f
    }

    public init(retain value: T) {
        box = { value }
    }

    public var value: T {
        box()
    }
}
