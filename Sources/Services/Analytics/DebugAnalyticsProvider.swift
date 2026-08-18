#if DEBUG
final class DebugAnalyticsProvider: AnalyticsProviderProtocol {
    func trackEvent(name: String, properties: [String : Any]?) {
        let properties = properties.map { " \($0)" } ?? ""
        log(log: "[Analytics][Event] \(name)\(properties)")
    }

    func trackScreen(name: String) {
        log(log: "[Analytics][Screen] \(name)")
    }
}
#endif
