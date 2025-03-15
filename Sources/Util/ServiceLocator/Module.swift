@MainActor
protocol Module {
    func registerDependencies(in serviceManager: ServiceManager)
}

extension ServiceManager {
    func register<T>(_ module: T) where T: Module {
        module.registerDependencies(in: self)
    }
}
