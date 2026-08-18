struct ActionEvent: GeneralTrackingEvent {
    var name: String
    var properties: [String: Any&Sendable]?

    func track(_ provider: any AnalyticsProviderProtocol) {
        provider.trackEvent(name: name, properties: properties)
    }
}
