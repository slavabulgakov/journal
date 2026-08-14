struct ScreenEvent: GeneralTrackingEvent {
    var name: String

    func track(_ provider: any AnalyticsProviderProtocol) {
        provider.trackScreen(name: name)
    }
}
