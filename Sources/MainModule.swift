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
        sm.register(service: dataSyncer)

        sm.register { _ in TransformConfigHolder() }
        sm.register { _ in SyncMonitor() }
        // Keep this observer alive for the whole app session so Core Data merges from iCloud can reload the call directory extension.
        let phoneNumbersCallDirectoryReloader = sm.make(factory: PhoneNumbersCallDirectoryReloader.init)
        sm.register(service: phoneNumbersCallDirectoryReloader)
        sm.register { locator in locator.make(factory: PhoneNumbersManager.init) }
    }
}
