import os
import SwiftUI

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

    @MainActor
    func trackEvent(name: String, properties: [String: Any]?)

    @MainActor
    func trackScreen(name: String)
}

extension AnalyticsProviderProtocol {
    @MainActor
    func performTracking(with event: any TrackingEvent) {
        guard let event = event as? GeneralTrackingEvent else { return }
        event.track(self)
    }
}

extension EnvironmentValues {
    @Entry
    var analytics: AnalyticsManagerProtocol = NullAnalyticsManager()

    private final class NullAnalyticsManager: AnalyticsManagerProtocol {
        func track(_ tracker: TrackingEvent...) {
            log(.unexpected(reason: "AnalyticsManager is not set in the app environment"))
        }
    }
}
