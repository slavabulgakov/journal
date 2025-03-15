import CoreData

struct MainModule: Module {
    let currentAuthor: TransactionAuthor

    func registerDependencies(in sm: ServiceManager) {
        sm.register { _ in CoreData.FileManager() }
        sm.register { locator in CoreData(currentAuthor, fileManager: locator.get()) }
    }
}
