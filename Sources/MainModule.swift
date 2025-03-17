import CoreData

struct MainModule: Module {
    let currentAuthor: TransactionAuthor
    let externalContent: ExternalContent

    func registerDependencies(in sm: ServiceManager) {
        sm.register(service: externalContent as ExternalContent)
        sm.register { _ in CoreData.FileManager() }
        sm.register { locator in
            let provider = PersistentContainerProvider(locator.get(), currentAuthor: currentAuthor)
            provider.setupDefaultDBIfNeeded()
            return provider.makePersistentContainer()
        }

        sm.register { locator in locator.make(factory: ContextProvider.init, parameters: currentAuthor) }

        let duplicatesEliminator = sm.make(factory: DuplicatesEliminator.init)
        sm.register(service: duplicatesEliminator)

        let entityListenersManager = sm.make(factory: EntityListenersManager.init)
        sm.register(service: entityListenersManager)

        let dataSyncer = sm.make(factory: DataSyncer.init, parameters: currentAuthor)
        dataSyncer.start()
        sm.register(service: dataSyncer)

        sm.register { locator in
            CoreData(currentAuthor, persistentContainer: locator.get(), entityListenersManager: locator.get())
        }
    }
}
