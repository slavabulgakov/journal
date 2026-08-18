protocol GeneralTrackingEvent: TrackingEvent {
    @MainActor
    func track(_ provider: AnalyticsProviderProtocol)
}
