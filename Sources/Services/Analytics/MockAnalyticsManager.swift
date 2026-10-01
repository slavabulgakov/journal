#if DEBUG
final class MockAnalyticsManager: AnalyticsManagerProtocol {
    func track(_ tracker: any TrackingEvent...) {
    }
}
#endif
