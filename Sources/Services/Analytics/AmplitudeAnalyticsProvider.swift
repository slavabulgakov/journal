import AmplitudeSwift
import Foundation

@MainActor
final class AmplitudeAnalyticsProvider: AnalyticsProviderProtocol {
    private let amplitude: Amplitude

    init() {
        let testFlightAPIKey = Self.apiKey(forInfoDictionaryKey: "AmplitudeTestFlightAPIKey")
        let appStoreAPIKey = Self.apiKey(forInfoDictionaryKey: "AmplitudeAppStoreAPIKey")
        let isTestFlight = Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
        let apiKey = isTestFlight ? testFlightAPIKey : appStoreAPIKey
        let configuration = Configuration(
            apiKey: apiKey,
            serverZone: .EU,
            autocapture: [.sessions, .appLifecycles, .screenViews, .elementInteractions, .frustrationInteractions]
        )
        amplitude = Amplitude(configuration: configuration)
    }

    static func apiKey(forInfoDictionaryKey key: String) -> String {
        guard let apiKey = Bundle.main.object(forInfoDictionaryKey: key) as? String else {
            log(.unexpected(reason: "Missing Amplitude API key with key: \(key)"))
            return ""
        }
        return apiKey
    }

    func performTracking(with event: any TrackingEvent) {
        guard let event = event as? JournalAnalyticsEvent else { return }
        amplitude.track(eventType: event.name, eventProperties: event.properties)
    }
}
