@MainActor
final class ServiceManager {
    let parent: ServiceLocator?
    private var services: [ObjectIdentifier: Any] = [:]
    private var factories: [ObjectIdentifier: (ServiceLocator) -> Any] = [:]

    init() {
        parent = nil
    }

    init(parent: ServiceLocator) {
        self.parent = parent
    }

    func register<T>(_ factory: @escaping (ServiceLocator) -> T) {
        factories[ObjectIdentifier(T.self)] = factory
    }

    func register<T>(autowire factory: @escaping () -> T) {
        register { _ in factory() }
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
            let instance = factory(ParentLocator(requestedType: type, serviceLocator: self))

            if let service = instance as? T {
                services[id] = service

                return service
            }
        }

        return parent?.getIfAvailable(type)
    }
}

private class ParentLocator: ServiceLocator {
    let requestedType: Any.Type
    let serviceLocator: ServiceManager

    init(requestedType: Any.Type, serviceLocator: ServiceManager) {
        self.requestedType = requestedType
        self.serviceLocator = serviceLocator
    }

    func getIfAvailable<T>(_ type: T.Type) -> T? {
        if type == requestedType {
            guard let parent = serviceLocator.parent else {
                preconditionFailure("Recursion detected: Trying to retrieve instance of \(type) while constructing \(type)!")
            }

            return parent.getIfAvailable(type)
        }

        return serviceLocator.getIfAvailable(type)
    }
}
