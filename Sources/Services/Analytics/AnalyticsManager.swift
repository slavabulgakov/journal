import os

protocol AnalyticsManagerProtocol: AnyObject, Sendable {
    @MainActor
    func track(_ tracker: TrackingEvent...)
}

final class AnalyticsManager: AnalyticsManagerProtocol, Sendable {
    private let providers = OSAllocatedUnfairLock<[AnalyticsProviderProtocol]>(uncheckedState: [])

    func register(_ provider: AnalyticsProviderProtocol) {
        providers.withLock { providers in
            providers.append(provider)
        }
    }

    func track(_ events: TrackingEvent...) {
        let providers = providers.withLock { $0 }
        for provider in providers {
            for event in events {
                provider.performTracking(with: event)
            }
        }
    }
}

protocol TrackingEvent: Sendable {}

protocol AnalyticsProviderProtocol: Sendable {
    @MainActor
    func performTracking(with event: TrackingEvent)
}
