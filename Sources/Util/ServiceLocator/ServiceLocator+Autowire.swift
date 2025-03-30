// periphery:ignore
extension ServiceLocator {
    func make<T, D0>(factory: @MainActor (D0) -> T) -> T {
        factory(get(D0.self))
    }

    func make<T, P0, D0>(factory: @MainActor (P0, D0) -> T, parameters p0: P0) -> T {
        factory(p0, get(D0.self))
    }

    func make<T, P0, P1, D0>(factory: @MainActor (P0, P1, D0) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, get(D0.self))
    }

    func make<T, P0, P1, P2, D0>(factory: @MainActor (P0, P1, P2, D0) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, get(D0.self))
    }

    func make<T, D0, D1>(factory: @MainActor (D0, D1) -> T) -> T {
        factory(get(D0.self), get(D1.self))
    }

    func make<T, P0, D0, D1>(factory: @MainActor (P0, D0, D1) -> T, parameters p0: P0) -> T {
        factory(p0, get(D0.self), get(D1.self))
    }

    func make<T, P0, P1, D0, D1>(factory: @MainActor (P0, P1, D0, D1) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, get(D0.self), get(D1.self))
    }

    func make<T, P0, P1, P2, D0, D1>(factory: @MainActor (P0, P1, P2, D0, D1) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, get(D0.self), get(D1.self))
    }

    func make<T, D0, D1, D2>(factory: @MainActor (D0, D1, D2) -> T) -> T {
        factory(get(D0.self), get(D1.self), get(D2.self))
    }

    func make<T, P0, D0, D1, D2>(factory: @MainActor (P0, D0, D1, D2) -> T, parameters p0: P0) -> T {
        factory(p0, get(D0.self), get(D1.self), get(D2.self))
    }

    func make<T, P0, P1, D0, D1, D2>(factory: @MainActor (P0, P1, D0, D1, D2) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, get(D0.self), get(D1.self), get(D2.self))
    }

    func make<T, P0, P1, P2, D0, D1, D2>(factory: @MainActor (P0, P1, P2, D0, D1, D2) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, get(D0.self), get(D1.self), get(D2.self))
    }

    func make<T, D0, D1, D2, D3>(factory: @MainActor (D0, D1, D2, D3) -> T) -> T {
        factory(get(D0.self), get(D1.self), get(D2.self), get(D3.self))
    }

    func make<T, P0, D0, D1, D2, D3>(factory: @MainActor (P0, D0, D1, D2, D3) -> T, parameters p0: P0) -> T {
        factory(p0, get(D0.self), get(D1.self), get(D2.self), get(D3.self))
    }

    func make<T, P0, P1, D0, D1, D2, D3>(factory: @MainActor (P0, P1, D0, D1, D2, D3) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, get(D0.self), get(D1.self), get(D2.self), get(D3.self))
    }

    func make<T, P0, P1, P2, D0, D1, D2, D3>(factory: @MainActor (P0, P1, P2, D0, D1, D2, D3) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, get(D0.self), get(D1.self), get(D2.self), get(D3.self))
    }

    func make<T, D0, D1, D2, D3, D4>(factory: @MainActor (D0, D1, D2, D3, D4) -> T) -> T {
        factory(get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self))
    }

    func make<T, P0, D0, D1, D2, D3, D4>(factory: @MainActor (P0, D0, D1, D2, D3, D4) -> T, parameters p0: P0) -> T {
        factory(p0, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self))
    }

    func make<T, P0, P1, D0, D1, D2, D3, D4>(factory: @MainActor (P0, P1, D0, D1, D2, D3, D4) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self))
    }

    func make<T, P0, P1, P2, D0, D1, D2, D3, D4>(factory: @MainActor (P0, P1, P2, D0, D1, D2, D3, D4) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self))
    }

    func make<T, D0, D1, D2, D3, D4, D5>(factory: @MainActor (D0, D1, D2, D3, D4, D5) -> T) -> T {
        factory(get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self))
    }

    func make<T, P0, D0, D1, D2, D3, D4, D5>(factory: @MainActor (P0, D0, D1, D2, D3, D4, D5) -> T, parameters p0: P0) -> T {
        factory(p0, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self))
    }

    func make<T, P0, P1, D0, D1, D2, D3, D4, D5>(factory: @MainActor (P0, P1, D0, D1, D2, D3, D4, D5) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self))
    }

    func make<T, P0, P1, P2, D0, D1, D2, D3, D4, D5>(factory: @MainActor (P0, P1, P2, D0, D1, D2, D3, D4, D5) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self))
    }

    func make<T, D0, D1, D2, D3, D4, D5, D6>(factory: @MainActor (D0, D1, D2, D3, D4, D5, D6) -> T) -> T {
        factory(get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self), get(D6.self))
    }

    func make<T, P0, D0, D1, D2, D3, D4, D5, D6>(factory: @MainActor (P0, D0, D1, D2, D3, D4, D5, D6) -> T, parameters p0: P0) -> T {
        factory(p0, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self), get(D6.self))
    }

    func make<T, P0, P1, D0, D1, D2, D3, D4, D5, D6>(factory: @MainActor (P0, P1, D0, D1, D2, D3, D4, D5, D6) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self), get(D6.self))
    }

    func make<T, P0, P1, P2, D0, D1, D2, D3, D4, D5, D6>(factory: @MainActor (P0, P1, P2, D0, D1, D2, D3, D4, D5, D6) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self), get(D6.self))
    }

    func make<T, D0, D1, D2, D3, D4, D5, D6, D7>(factory: @MainActor (D0, D1, D2, D3, D4, D5, D6, D7) -> T) -> T {
        factory(get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self), get(D6.self), get(D7.self))
    }

    func make<T, P0, D0, D1, D2, D3, D4, D5, D6, D7>(factory: @MainActor (P0, D0, D1, D2, D3, D4, D5, D6, D7) -> T, parameters p0: P0) -> T {
        factory(p0, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self), get(D6.self), get(D7.self))
    }

    func make<T, P0, P1, D0, D1, D2, D3, D4, D5, D6, D7>(factory: @MainActor (P0, P1, D0, D1, D2, D3, D4, D5, D6, D7) -> T, parameters p0: P0, _ p1: P1) -> T {
        factory(p0, p1, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self), get(D6.self), get(D7.self))
    }

    func make<T, P0, P1, P2, D0, D1, D2, D3, D4, D5, D6, D7>(factory: @MainActor (P0, P1, P2, D0, D1, D2, D3, D4, D5, D6, D7) -> T, parameters p0: P0, _ p1: P1, _ p2: P2) -> T {
        factory(p0, p1, p2, get(D0.self), get(D1.self), get(D2.self), get(D3.self), get(D4.self), get(D5.self), get(D6.self), get(D7.self))
    }
}
