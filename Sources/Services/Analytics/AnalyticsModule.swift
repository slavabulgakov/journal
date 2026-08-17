struct AnalyticsModule: Module {
    func registerDependencies(in serviceManager: ServiceManager) {
        serviceManager.register(autowire: AmplitudeAnalyticsProvider.init)
        serviceManager.register { locator in
            locator.get(AmplitudeAnalyticsProvider.self) as AnalyticsProviderProtocol
        }
        serviceManager.register(autowire: DebugAnalyticsProvider.init)
        serviceManager.register { locator in
            let analyticsManager = AnalyticsManager()
            #if DEBUG
            analyticsManager.register(locator.get(DebugAnalyticsProvider.self))
            #else
            analyticsManager.register(locator.get(AmplitudeAnalyticsProvider.self))
            #endif
            return analyticsManager as AnalyticsManagerProtocol
        }
    }
}
