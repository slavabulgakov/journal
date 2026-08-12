#if DEBUG
final class DebugAnalyticsProvider: AnalyticsProviderProtocol {
    func performTracking(with event: any TrackingEvent) {
        guard let event = event as? JournalAnalyticsEvent else { return }
        let properties = event.properties.map { " \($0)" } ?? ""
        log(log: "[Analytics] \(event.name)\(properties)")
    }
}
#endif
