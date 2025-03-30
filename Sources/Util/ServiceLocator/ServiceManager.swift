@MainActor
final class ServiceManager {
    private var services: [ObjectIdentifier: Any] = [:]
    private var factories: [ObjectIdentifier: (ServiceLocator) -> Any] = [:]

    func register<T>(_ factory: @escaping (ServiceLocator) -> T) {
        factories[ObjectIdentifier(T.self)] = factory
    }

    func register<T>(service: T) {
        services[ObjectIdentifier(T.self)] = service
    }
}

extension ServiceManager: ServiceLocator {
    func get<T>(_ type: T.Type) -> T {
        guard let result = getIfAvailable(T.self) else {
            preconditionFailure("Missing dependency \(type)")
        }

        return result
    }

    func getIfAvailable<T>(_ type: T.Type) -> T? {
        if let result = self as? T {
            return result
        }

        let id = ObjectIdentifier(type)
        if let instance = services[id] {
            assert(instance is T)

            if let instance = instance as? T {
                return instance
            }
        }

        if let factory = factories[id] {
            let instance = factory(self)

            if let service = instance as? T {
                services[id] = service

                return service
            }
        }

        return nil
    }
}
