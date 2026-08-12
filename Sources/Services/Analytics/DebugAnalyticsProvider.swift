#if DEBUG
final class DebugAnalyticsProvider: AnalyticsProviderProtocol {
    func performTracking(with event: any TrackingEvent) {
    }
}
#endif
