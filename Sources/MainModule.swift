import CoreData

struct MainModule: Module {
    let currentAuthor: TransactionAuthor

    func registerDependencies(in sm: ServiceManager) {
        sm.register { _ in JournalFileManager() }
        sm.register { locator in
            let provider = PersistentContainerProvider(locator.get(), currentAuthor: currentAuthor)
            provider.setupDefaultDBIfNeeded()
            return provider.makePersistentContainer()
        }

        sm.register { locator in locator.make(factory: ContextProvider.init, parameters: currentAuthor) }

        sm.register { _ in TimestampManager() }

        let duplicatesEliminator = sm.make(factory: DuplicatesEliminator.init, parameters: currentAuthor)
        sm.register(service: duplicatesEliminator)

        let entityListenersManager = sm.make(factory: EntityListenersManager.init)
        sm.register(service: entityListenersManager)

        let dataSyncer = sm.make(factory: DataSyncer.init, parameters: currentAuthor)
        dataSyncer.start()
        sm.register(service: dataSyncer)

        let persistentHistoryCleaner = sm.make(factory: PersistentHistoryCleaner.init, parameters: currentAuthor)
        persistentHistoryCleaner.start()
        sm.register(service: persistentHistoryCleaner)

        sm.register { _ in TransformConfigHolder() }
        sm.register { _ in SyncMonitor() }
    }
}
