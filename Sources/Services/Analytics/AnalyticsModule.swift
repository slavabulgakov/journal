struct AnalyticsModule: Module {
    func registerDependencies(in serviceManager: ServiceManager) {
        serviceManager.register { locator in
            let provider = AmplitudeAnalyticsProvider()
            return provider as AnalyticsProviderProtocol
        }
        serviceManager.register { locator in
            let analyticsManager = AnalyticsManager()
            #if DEBUG
            analyticsManager.register(DebugAnalyticsProvider())
            #else
            analyticsManager.register(AmplitudeAnalyticsProvider())
            #endif
            return analyticsManager as AnalyticsManagerProtocol
        }
    }
}
