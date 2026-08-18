import Foundation

struct AnalyticsModule: Module {
    private static let disabledUserDefaultsKey = "analytics_disabled"
    private static let defaults = UserDefaults.appGroup
    static var isDisabled: Bool {
        get {
            defaults.bool(forKey: Self.disabledUserDefaultsKey)
        }
        set {
            defaults.set(newValue, forKey: Self.disabledUserDefaultsKey)
        }
    }

    func registerDependencies(in serviceManager: ServiceManager) {
        serviceManager.register(autowire: AmplitudeAnalyticsProvider.init)
        serviceManager.register { locator in
            locator.get(AmplitudeAnalyticsProvider.self) as AnalyticsProviderProtocol
        }
        #if DEBUG
        serviceManager.register(autowire: DebugAnalyticsProvider.init)
        #endif
        serviceManager.register { locator in
            let analyticsManager = AnalyticsManager()
            #if DEBUG
            analyticsManager.register(locator.get(DebugAnalyticsProvider.self))
            #else
            if !Self.isDisabled {
                analyticsManager.register(locator.get(AmplitudeAnalyticsProvider.self))
            }
            #endif
            return analyticsManager as AnalyticsManagerProtocol
        }
    }
}
