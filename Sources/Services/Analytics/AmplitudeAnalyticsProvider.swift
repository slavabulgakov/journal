import AmplitudeSwift
import Foundation

@MainActor
final class AmplitudeAnalyticsProvider: AnalyticsProviderProtocol {
    private let amplitude: Amplitude?

    init() {
        let isTestFlight = Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
        let apiKey = if isTestFlight {
            Self.apiKey(forInfoDictionaryKey: "AmplitudeTestFlightAPIKey")
        } else {
            Self.apiKey(forInfoDictionaryKey: "AmplitudeAppStoreAPIKey")
        }
        guard !apiKey.isEmpty else {
            amplitude = nil
            return
        }
        
        #if DEBUG
        let logLevel: LogLevel = .debug
        #else
        let logLevel: LogLevel = Configuration.Defaults.logLevel
        #endif

        let configuration = Configuration(
            apiKey: apiKey,
            logLevel: logLevel,
            serverZone: .EU,
            autocapture: [.sessions, .appLifecycles, .screenViews, .elementInteractions, .frustrationInteractions],
        )

        amplitude = Amplitude(configuration: configuration)
    }

    static func apiKey(forInfoDictionaryKey key: String) -> String {
        guard let apiKey = Bundle.main.object(forInfoDictionaryKey: key) as? String, !apiKey.isEmpty else {
            log(.unexpected(reason: "Missing Amplitude API key with key: \(key)"))
            return ""
        }
        return apiKey
    }

    func trackScreen(name: String) {
        amplitude?.track(event: ScreenViewedEvent(screenName: name))
    }

    func trackEvent(name: String, properties: [String : Any]?) {
        amplitude?.track(eventType: name, eventProperties: properties)
    }
}
