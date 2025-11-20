// periphery:ignore
extension ServiceLocator {
    func make<T, each D>(factory: (repeat each D) -> T) -> T {
        factory(repeat get((each D).self))
    }

    func make<T, P0, each D>(factory: (P0, repeat each D) -> T, parameters p0: P0) -> T {
        factory(p0, repeat get((each D).self))
    }

    func make<T, P0, P1, each D>(factory: (P0, P1, repeat each D) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, repeat get((each D).self))
    }

    func make<T, P0, P1, P2, each D>(factory: (P0, P1, P2, repeat each D) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, repeat get((each D).self))
    }
}
